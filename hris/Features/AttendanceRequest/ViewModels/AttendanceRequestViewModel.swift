import Foundation
import Observation

@MainActor
@Observable
final class AttendanceRequestViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var allRequests: [AttendanceRequestModel] = []
    var nextCursor: String?
    var hasMore = true

    private var filterStatus: String?
    private var filterDate: String?

    private(set) var monthRequests: [String: [AttendanceRequestModel]] = [:]
    private(set) var loadingMonths: Set<String> = []
    private(set) var failedMonths: Set<String> = []
    private(set) var monthRevision = 0
    private var monthGeneration = 0

    private static let monthPageSize = 100
    private static let monthMaxPages = 10

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func setFilters(status: String? = nil, date: String? = nil, refetch: Bool = true) async {
        filterStatus = status
        filterDate = date
        if refetch {
            await fetchAttendanceRequests(isRefresh: true)
        }
    }

    func deleteRequest(_ id: Int) async -> Bool {
        if id == 0 { return false }
        guard let index = allRequests.firstIndex(where: { $0.id == id }) else { return false }

        let removed = allRequests[index]
        allRequests.remove(at: index)

        do {
            try await api.delete("/attendance-request/\(id)")
            invalidateMonthRequests()
            return true
        } catch let error as ApiError {
            allRequests.insert(removed, at: min(index, allRequests.count))
            errorMessage = error.errorDescription
            return false
        } catch {
            allRequests.insert(removed, at: min(index, allRequests.count))
            errorMessage = error.localizedDescription
            return false
        }
    }

    func createRequest(
        date: String,
        shiftId: Int? = nil,
        checkIn: String? = nil,
        checkOut: String? = nil,
        reason: String,
        attachmentInData: Foundation.Data? = nil,
        attachmentOutData: Foundation.Data? = nil
    ) async -> Bool {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        var fields: [String: Any] = [
            "request_date": date,
            "reason": reason,
            "checkin": checkIn != nil ? 1 : 0,
            "checkout": checkOut != nil ? 1 : 0
        ]
        if let shiftId {
            fields["shift_id"] = shiftId
        }
        if let checkIn {
            fields["checkintime"] = checkIn
        }
        if let checkOut {
            fields["checkouttime"] = checkOut
        }

        var files: [MultipartFilePart] = []
        let timestamp = Int(Foundation.Date().timeIntervalSince1970)
        if let attachmentInData {
            files.append(
                MultipartFilePart(
                    data: attachmentInData,
                    name: "checkinfile",
                    filename: "checkinfile_\(timestamp).jpg",
                    mimeType: "image/jpeg"
                )
            )
        }
        if let attachmentOutData {
            files.append(
                MultipartFilePart(
                    data: attachmentOutData,
                    name: "checkoutfile",
                    filename: "checkoutfile_\(timestamp).jpg",
                    mimeType: "image/jpeg"
                )
            )
        }

        do {
            try await api.postMultipart("/attendance-request", fields: fields, files: files)
            invalidateMonthRequests()
            await fetchAttendanceRequests(isRefresh: true)
            return true
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func requests(inMonthOf date: Foundation.Date) -> [AttendanceRequestModel]? {
        monthRequests[Self.monthKey(date)]
    }

    func isMonthLoading(_ date: Foundation.Date) -> Bool {
        loadingMonths.contains(Self.monthKey(date))
    }

    func monthFailed(_ date: Foundation.Date) -> Bool {
        failedMonths.contains(Self.monthKey(date))
    }

    func invalidateMonthRequests() {
        monthGeneration += 1
        monthRequests.removeAll()
        loadingMonths.removeAll()
        failedMonths.removeAll()
        monthRevision += 1
    }

    func reset() {
        monthGeneration += 1
        monthRequests.removeAll()
        loadingMonths.removeAll()
        failedMonths.removeAll()
        allRequests = []
        nextCursor = nil
        hasMore = true
        errorMessage = nil
        monthRevision += 1
    }

    func fetchMonthRequests(_ date: Foundation.Date, force: Bool = false) async {
        let key = Self.monthKey(date)
        if loadingMonths.contains(key) { return }
        if !force && monthRequests[key] != nil { return }
        guard let month = AttendanceFormatters.gregorian.dateInterval(of: .month, for: date) else { return }

        loadingMonths.insert(key)
        let generation = monthGeneration
        defer {
            if generation == monthGeneration {
                loadingMonths.remove(key)
            }
        }

        let lastDay = AttendanceFormatters.gregorian.date(byAdding: .day, value: -1, to: month.end) ?? month.end
        var collected: [AttendanceRequestModel] = []
        var seen = Set<Int>()
        var cursor: String?

        do {
            for _ in 0..<Self.monthMaxPages {
                var params: [String: Any] = [
                    "limit": Self.monthPageSize,
                    "from": AttendanceFormatters.apiDate.string(from: month.start),
                    "to": AttendanceFormatters.apiDate.string(from: lastDay)
                ]
                if let cursor {
                    params["cursor"] = cursor
                }

                let data = try await api.get("/attendance-request", query: params)
                let parsed = try api.decode(AttendanceRequestResponse.self, from: data)

                var reachedEarlierMonth = false
                for item in parsed.payload ?? [] {
                    guard let day = item.requestDay else { continue }
                    if day < month.start {
                        reachedEarlierMonth = true
                    } else if day < month.end, seen.insert(item.id).inserted {
                        collected.append(item)
                    }
                }

                cursor = parsed.meta?.nextCursor
                if reachedEarlierMonth || cursor == nil || parsed.meta?.hasMore != true { break }
            }
            guard generation == monthGeneration else { return }
            monthRequests[key] = collected
            failedMonths.remove(key)
            monthRevision += 1
        } catch {
            guard generation == monthGeneration, !Task.isCancelled else { return }
            failedMonths.insert(key)
            monthRevision += 1
        }
    }

    private static func monthKey(_ date: Foundation.Date) -> String {
        let components = AttendanceFormatters.gregorian.dateComponents([.year, .month], from: date)
        return "\(components.year ?? 0)-\(components.month ?? 0)"
    }

    func fetchAttendanceRequests(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
            allRequests = []
        }
        defer { isLoading = false }

        var params: [String: Any] = ["limit": 10]
        if let cursor {
            params["cursor"] = cursor
        }
        if let filterStatus, !filterStatus.isEmpty {
            params["status"] = filterStatus
        }
        if let filterDate, !filterDate.isEmpty {
            params["date"] = filterDate
        }

        do {
            let data = try await api.get("/attendance-request", query: params)
            let parsed = try api.decode(AttendanceRequestResponse.self, from: data)
            nextCursor = parsed.meta?.nextCursor
            hasMore = parsed.meta?.hasMore ?? false

            if let payload = parsed.payload {
                if isRefresh {
                    allRequests = payload
                } else {
                    let existingIds = Set(allRequests.map(\.id))
                    let unique = payload.filter { !existingIds.contains($0.id) }
                    if unique.isEmpty && cursor != nil {
                        hasMore = false
                    } else {
                        allRequests.append(contentsOf: unique)
                    }
                }
            } else if isRefresh {
                allRequests = []
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.AttendanceRequest.unexpectedError(error.localizedDescription)
        }
    }
}
