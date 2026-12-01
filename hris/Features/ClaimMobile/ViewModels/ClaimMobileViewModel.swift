import Foundation
import Observation

@MainActor
@Observable
final class ClaimMobileViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var allMobiles: [ClaimMobile] = []
    var nextCursor: String?
    var hasMore = true

    private var filterStatus: String?
    private var filterDate: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func setFilters(status: String?, date: String? = nil, refetch: Bool = true) async {
        filterStatus = status
        filterDate = date
        if refetch {
            await fetchMobiles(isRefresh: true)
        }
    }

    func deleteMobile(_ id: Int) async -> Bool {
        if id == 0 { return false }
        guard let index = allMobiles.firstIndex(where: { $0.id == id }) else { return false }

        let removed = allMobiles.remove(at: index)

        do {
            try await api.delete("/claim-mobile/\(id)")
            return true
        } catch let error as ApiError {
            allMobiles.insert(removed, at: min(index, allMobiles.count))
            errorMessage = error.errorDescription
            return false
        } catch {
            allMobiles.insert(removed, at: min(index, allMobiles.count))
            errorMessage = error.localizedDescription
            return false
        }
    }

    func createMobile(
        purchaseDate: String,
        phone: String,
        amount: String,
        remarks: String,
        attachment: MultipartFilePart? = nil,
        periodMonth: Int?,
        periodYear: Int?
    ) async -> Bool {
        isLoading = true
        errorMessage = nil

        let fields: [String: Any] = [
            "purchase_date": purchaseDate,
            "phone": phone,
            "amount": amount,
            "remarks": remarks,
            "period_month": periodMonth.map(String.init) ?? "null",
            "period_year": periodYear.map(String.init) ?? "null"
        ]

        do {
            try await api.postMultipart(
                "/claim-mobile",
                fields: fields,
                files: attachment.map { [$0] } ?? []
            )
            isLoading = false
            Task { await self.fetchMobiles(isRefresh: true) }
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

    func fetchMobiles(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
            allMobiles = []
        }
        defer { isLoading = false }

        var params: [String: Any] = ["limit": 10]
        if let cursor { params["cursor"] = cursor }
        if let filterStatus, !filterStatus.isEmpty { params["status"] = filterStatus }
        if let filterDate, !filterDate.isEmpty { params["date"] = filterDate }

        do {
            let data = try await api.get("/claim-mobile", query: params)
            let parsed = try api.decode(ClaimMobileResponse.self, from: data)
            nextCursor = parsed.meta?.nextCursor
            hasMore = parsed.meta?.hasMore ?? false

            if let payload = parsed.payload {
                if isRefresh {
                    allMobiles = payload
                } else {
                    let existingIds = Set(allMobiles.map(\.id))
                    let unique = payload.filter { !existingIds.contains($0.id) }
                    if unique.isEmpty && cursor != nil {
                        hasMore = false
                    } else {
                        allMobiles.append(contentsOf: unique)
                    }
                }
            } else if isRefresh {
                allMobiles = []
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.ClaimMobile.unexpectedError(error.localizedDescription)
        }
    }
}
