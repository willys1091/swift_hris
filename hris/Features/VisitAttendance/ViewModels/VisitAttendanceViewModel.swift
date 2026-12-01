import Foundation
import Observation

@MainActor
@Observable
final class VisitAttendanceViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var allVisits: [VisitAttendanceModel] = []
    var nextCursor: String?
    var hasMore = true

    var sites: [VisitSite] = []
    var isLoadingSite = false
    var siteNextCursor: String?
    var siteHasMore = true

    private var filterStatus: String?
    private var filterDate: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func setFilters(status: String? = nil, date: String? = nil, refetch: Bool = true) async {
        filterStatus = status
        filterDate = date
        if refetch {
            await fetchVisitAttendances(isRefresh: true)
        }
    }

    func deleteVisit(_ id: Int) async -> Bool {
        if id == 0 { return false }
        guard let index = allVisits.firstIndex(where: { $0.id == id }) else { return false }

        let removed = allVisits[index]
        allVisits.remove(at: index)

        do {
            try await api.delete("/visit-attendance/\(id)")
            return true
        } catch let error as ApiError {
            allVisits.insert(removed, at: min(index, allVisits.count))
            errorMessage = error.errorDescription
            return false
        } catch {
            allVisits.insert(removed, at: min(index, allVisits.count))
            errorMessage = error.localizedDescription
            return false
        }
    }

    func createVisit(
        siteId: Int,
        date: String,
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
            "site_id": siteId,
            "request_date": date,
            "reason": reason,
            "checkin": checkIn != nil ? 1 : 0,
            "checkout": checkOut != nil ? 1 : 0
        ]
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
                    filename: "checkin_\(timestamp).jpg",
                    mimeType: "image/jpeg"
                )
            )
        }
        if let attachmentOutData {
            files.append(
                MultipartFilePart(
                    data: attachmentOutData,
                    name: "checkoutfile",
                    filename: "checkout_\(timestamp).jpg",
                    mimeType: "image/jpeg"
                )
            )
        }

        do {
            try await api.postMultipart("/visit-attendance", fields: fields, files: files)
            await fetchVisitAttendances(isRefresh: true)
            return true
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func fetchVisitAttendances(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
            allVisits = []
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
            let data = try await api.get("/visit-attendance", query: params)
            let parsed = try api.decode(VisitAttendanceResponse.self, from: data)
            nextCursor = parsed.meta?.nextCursor
            hasMore = parsed.meta?.hasMore ?? false

            if let payload = parsed.payload {
                if isRefresh {
                    allVisits = payload
                } else {
                    let existingIds = Set(allVisits.map(\.id))
                    let unique = payload.filter { !existingIds.contains($0.id) }
                    if unique.isEmpty && cursor != nil {
                        hasMore = false
                    } else {
                        allVisits.append(contentsOf: unique)
                    }
                }
            } else if isRefresh {
                allVisits = []
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.VisitAttendance.unexpectedError(error.localizedDescription)
        }
    }

    func fetchSites(keyword: String = "", isLoadMore: Bool = false) async {
        if isLoadingSite { return }

        if !isLoadMore {
            isLoadingSite = true
            sites = []
            siteNextCursor = nil
            siteHasMore = true
        } else if !siteHasMore {
            return
        }
        defer { isLoadingSite = false }

        var params: [String: Any] = ["limit": 20]
        if !keyword.isEmpty { params["search"] = keyword }
        if isLoadMore, let siteNextCursor { params["cursor"] = siteNextCursor }

        do {
            let data = try await api.get("/visit-site", query: params)
            let parsed = try api.decode(VisitSiteResponse.self, from: data)
            if isLoadMore {
                sites.append(contentsOf: parsed.data)
            } else {
                sites = parsed.data
            }
            siteNextCursor = parsed.meta?.nextCursor
            siteHasMore = parsed.meta?.hasMore ?? false
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.VisitAttendance.unexpectedError(error.localizedDescription)
        }
    }

    func clearSites() {
        sites = []
        siteNextCursor = nil
        siteHasMore = true
    }
}
