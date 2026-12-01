import Foundation
import Observation

@MainActor
@Observable
final class LeaveRequestViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var allRequests: [LeaveRequest] = []
    var nextCursor: String?
    var hasMore = true

    private var filterStatus: String?
    private var filterDate: String?

    private(set) var monthLeaves: [String: [LeaveRequest]] = [:]
    private(set) var loadingMonths: Set<String> = []
    private(set) var failedMonths: Set<String> = []
    private(set) var monthRevision = 0
    private var monthGeneration = 0

    private static let monthPageSize = 100
    private static let monthMaxPages = 10
    private static let longestLeaveDays = 60

    var substitutes: [Substitute] = []
    var isLoadingSubstitute = false
    private var substituteNextCursor: String?
    var substituteHasMore = true

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func setFilters(status: String?, date: String? = nil, refetch: Bool = true) async {
        filterStatus = status
        filterDate = date
        if refetch {
            await fetchLeaveRequests(isRefresh: true)
        }
    }

    func deleteRequest(_ id: Int) async -> Bool {
        if id == 0 { return false }
        guard let index = allRequests.firstIndex(where: { $0.id == id }) else { return false }

        let removed = allRequests.remove(at: index)

        do {
            try await api.delete("/leave-request/\(id)")
            invalidateMonthLeaves()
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

    func preview(typeId: Int, startDate: String, endDate: String) async -> LeavePreview? {
        do {
            let data = try await api.get("/leave-request/preview", query: [
                "leave_type_id": typeId,
                "start_date": startDate,
                "end_date": endDate
            ])
            return try api.decode(LeavePreviewResponse.self, from: data).data
        } catch {
            return nil
        }
    }

    func createRequest(
        startDate: String,
        endDate: String,
        leaveTypeId: Int,
        substituteId: Int,
        reason: String,
        attachment: MultipartFilePart? = nil
    ) async -> Bool {
        isLoading = true
        errorMessage = nil

        let fields: [String: Any] = [
            "start_date": startDate,
            "end_date": endDate,
            "leave_type_id": leaveTypeId,
            "substitute_id": substituteId,
            "reason": reason
        ]

        do {
            try await api.postMultipart(
                "/leave-request",
                fields: fields,
                files: attachment.map { [$0] } ?? []
            )
            isLoading = false
            Task { await self.fetchLeaveRequests(isRefresh: true) }
            invalidateMonthLeaves()
            return true
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            isLoading = false
            return false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }

    func leaves(inMonthOf date: Foundation.Date) -> [LeaveRequest]? {
        monthLeaves[Self.monthKey(date)]
    }

    func isMonthLoading(_ date: Foundation.Date) -> Bool {
        loadingMonths.contains(Self.monthKey(date))
    }

    func monthFailed(_ date: Foundation.Date) -> Bool {
        failedMonths.contains(Self.monthKey(date))
    }

    func invalidateMonthLeaves() {
        monthGeneration += 1
        monthLeaves.removeAll()
        loadingMonths.removeAll()
        failedMonths.removeAll()
        monthRevision += 1
    }

    func reset() {
        monthGeneration += 1
        monthLeaves.removeAll()
        loadingMonths.removeAll()
        failedMonths.removeAll()
        allRequests = []
        nextCursor = nil
        hasMore = true
        errorMessage = nil
        monthRevision += 1
    }

    func fetchMonthLeaves(_ date: Foundation.Date, force: Bool = false) async {
        let key = Self.monthKey(date)
        if loadingMonths.contains(key) { return }
        if !force && monthLeaves[key] != nil { return }
        guard let month = AttendanceFormatters.gregorian.dateInterval(of: .month, for: date) else { return }

        loadingMonths.insert(key)
        let generation = monthGeneration
        defer {
            if generation == monthGeneration {
                loadingMonths.remove(key)
            }
        }

        let lastDay = AttendanceFormatters.gregorian.date(byAdding: .day, value: -1, to: month.end) ?? month.end
        let oldestStart = AttendanceFormatters.gregorian.date(byAdding: .day, value: -Self.longestLeaveDays, to: month.start) ?? month.start
        var collected: [LeaveRequest] = []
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

                let data = try await api.get("/leave-request", query: params)
                let parsed = try api.decode(LeaveRequestResponse.self, from: data)

                var reachedOlder = false
                for item in parsed.payload ?? [] {
                    if let first = item.firstDay, first < oldestStart {
                        reachedOlder = true
                    }
                    let overlaps = item.coveredDays.contains { $0 >= month.start && $0 < month.end }
                    if overlaps, seen.insert(item.id).inserted {
                        collected.append(item)
                    }
                }

                cursor = parsed.meta?.nextCursor
                if reachedOlder || cursor == nil || parsed.meta?.hasMore != true { break }
            }
            guard generation == monthGeneration else { return }
            monthLeaves[key] = collected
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

    func fetchLeaveRequests(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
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
        if let cursor { params["cursor"] = cursor }
        if let filterStatus, !filterStatus.isEmpty { params["status"] = filterStatus }
        if let filterDate, !filterDate.isEmpty { params["date"] = filterDate }

        do {
            let data = try await api.get("/leave-request", query: params)
            let parsed = try api.decode(LeaveRequestResponse.self, from: data)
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
            errorMessage = L10n.LeaveRequest.unexpectedError(error.localizedDescription)
        }
    }

    func fetchSubstitutes(keyword: String = "", isLoadMore: Bool = false) async {
        if isLoadingSubstitute { return }

        if !isLoadMore {
            isLoadingSubstitute = true
            substitutes = []
            substituteNextCursor = nil
            substituteHasMore = true
        } else if !substituteHasMore {
            return
        } else {
            // jalur load-more juga ditandai sibuk agar sentinel tidak
            // menembakkan cursor yang sama dua kali (baris duplikat)
            isLoadingSubstitute = true
        }
        defer { isLoadingSubstitute = false }

        var params: [String: Any] = ["limit": 20]
        if !keyword.isEmpty { params["search"] = keyword }
        if isLoadMore, let substituteNextCursor { params["cursor"] = substituteNextCursor }

        do {
            let data = try await api.get("/leave-request/substitute", query: params)
            let parsed = try api.decode(LeaveRequestSubstituteResponse.self, from: data)
            if isLoadMore {
                substitutes.append(contentsOf: parsed.data)
            } else {
                substitutes = parsed.data
            }
            substituteNextCursor = parsed.meta?.nextCursor
            substituteHasMore = parsed.meta?.hasMore ?? false
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.LeaveRequest.unexpectedError(error.localizedDescription)
        }
    }

    func clearSubstitutes() {
        substitutes = []
        substituteNextCursor = nil
        substituteHasMore = true
    }
}
