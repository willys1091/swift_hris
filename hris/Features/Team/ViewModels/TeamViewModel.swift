import Foundation
import Observation

@MainActor
@Observable
final class TeamViewModel {
    private let api: ApiService
    private let storage: StorageService

    private(set) var members: [TeamMember] = []
    private(set) var date: String?
    private(set) var hasMore = false
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var loadMoreFailed = false
    private(set) var hasLoaded = false
    private(set) var search = ""
    var errorMessage: String?

    private var page = 1
    private var requestID = 0
    private var loadedAt: Date?
    private static let pageSize = 50

    var today: String {
        TeamDate.key(date) ?? TeamDate.todayKey()
    }

    var isStale: Bool {
        guard let loadedAt else { return false }
        return Date().timeIntervalSince(loadedAt) > 300 || !Calendar.current.isDate(loadedAt, inSameDayAs: Date())
    }

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func load(search: String) async {
        if search != self.search {
            self.search = search
            members = []
            hasMore = false
            hasLoaded = false
        }
        await fetch(page: 1)
    }

    func refresh() async {
        await fetch(page: 1)
    }

    func loadMore(retry: Bool = false) async {
        guard hasLoaded, hasMore, !isLoading, !isLoadingMore, retry || !loadMoreFailed else { return }
        await fetch(page: page + 1)
    }

    func reset() {
        requestID += 1
        members = []
        date = nil
        hasMore = false
        isLoading = false
        isLoadingMore = false
        loadMoreFailed = false
        hasLoaded = false
        search = ""
        errorMessage = nil
        page = 1
        loadedAt = nil
    }

    private func fetch(page target: Int) async {
        requestID += 1
        let request = requestID
        let isFirstPage = target == 1

        errorMessage = nil
        loadMoreFailed = false
        if isFirstPage {
            isLoading = true
            isLoadingMore = false
        } else {
            isLoadingMore = true
        }
        defer {
            if request == requestID {
                isLoading = false
                isLoadingMore = false
            }
        }

        var params: [String: Any] = ["page": target, "limit": Self.pageSize]
        if !search.isEmpty {
            params["search"] = search
        }

        do {
            let data = try await api.get("/team", query: params)
            let parsed = try api.decode(TeamResponse.self, from: data)
            guard request == requestID else { return }

            let payload = parsed.payload ?? []
            if let meta = parsed.meta {
                if let metaDate = meta.date { date = metaDate }
                hasMore = meta.hasMore ?? false
            } else {
                hasMore = false
            }
            page = target

            if isFirstPage {
                members = Self.unique(payload)
                hasLoaded = true
                loadedAt = Date()
            } else {
                let existingIds = Set(members.map(\.id))
                let fresh = Self.unique(payload).filter { !existingIds.contains($0.id) }
                if fresh.isEmpty {
                    hasMore = false
                } else {
                    members.append(contentsOf: fresh)
                }
            }
        } catch let error as ApiError {
            guard request == requestID, !Task.isCancelled else { return }
            errorMessage = error.errorDescription
            loadMoreFailed = !isFirstPage
        } catch {
            guard request == requestID, !Task.isCancelled else { return }
            errorMessage = L10n.Team.unexpectedError(error.localizedDescription)
            loadMoreFailed = !isFirstPage
        }
    }

    private static func unique(_ items: [TeamMember]) -> [TeamMember] {
        var seen = Set<Int>()
        return items.filter { seen.insert($0.id).inserted }
    }
}
