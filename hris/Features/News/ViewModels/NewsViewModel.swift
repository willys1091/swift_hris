import Foundation
import Observation

@MainActor
@Observable
final class NewsViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var allNews: [NewsPayload] = []
    var nextCursor: String?
    var hasMore = true
    var searchQuery = ""
    private(set) var typeFilter: NewsType?
    private(set) var latestNews: [NewsPayload] = []
    private var requestID = 0

    var displayNews: [NewsPayload] {
        if searchQuery.isEmpty { return allNews }
        let q = searchQuery.lowercased()
        return allNews.filter { item in
            (item.title?.lowercased() ?? "").contains(q)
                || (item.description?.lowercased() ?? "").contains(q)
        }
    }

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func setSearchQuery(_ query: String) {
        searchQuery = query
    }

    func fetchNews(type: NewsType?) async {
        if type != typeFilter {
            typeFilter = type
            allNews = []
        }
        await fetchNews(isRefresh: true)
    }

    func fetchNews(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }
        requestID += 1
        let request = requestID

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
        }
        defer { if request == requestID { isLoading = false } }

        var params: [String: Any] = ["limit": 10]
        if let cursor {
            params["cursor"] = cursor
        }
        let requestedType = typeFilter
        if let requestedType {
            params["type"] = requestedType.rawValue
        }

        do {
            let data = try await api.get("/news", query: params)
            let parsed = try api.decode(NewsResponse.self, from: data)
            if isRefresh && requestedType == nil {
                latestNews = parsed.payload ?? []
            }
            guard request == requestID else { return }

            nextCursor = parsed.meta?.nextCursor
            hasMore = parsed.meta?.hasMore ?? false

            if let payload = parsed.payload {
                if isRefresh {
                    allNews = payload
                } else {
                    let existingIds = Set(allNews.map(\.id))
                    let unique = payload.filter { !existingIds.contains($0.id) }
                    if unique.isEmpty {
                        hasMore = false
                    } else {
                        allNews.append(contentsOf: unique)
                    }
                }
            } else if isRefresh {
                allNews = []
            }
        } catch let error as ApiError {
            guard request == requestID, !Task.isCancelled else { return }
            errorMessage = error.errorDescription
        } catch {
            guard request == requestID, !Task.isCancelled else { return }
            errorMessage = L10n.News.unexpectedError(error.localizedDescription)
        }
    }

    func fetchNewsDetail(id: Int) async -> NewsPayload? {
        do {
            let data = try await api.get("/news/\(id)")
            return try api.decode(NewsDetailResponse.self, from: data).data
        } catch {
            return nil
        }
    }
}
