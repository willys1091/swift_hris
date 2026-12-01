import Foundation
import Observation

@MainActor
@Observable
final class NotificationViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var notifications: [NotificationItem] = []
    var nextCursor: String?
    var hasMore = true

    var hasUnread: Bool {
        notifications.contains { $0.isRead != true }
    }

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func fetchNotifications(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
        }
        defer { isLoading = false }

        var query: [String: Any] = ["limit": 10]
        if let cursor {
            query["cursor"] = cursor
        }

        do {
            let data = try await api.get("/notification", query: query)
            let parsed = try api.decode(NotificationResponse.self, from: data)

            nextCursor = parsed.meta?.nextCursor
            hasMore = parsed.meta?.hasMore ?? false

            let newItems = parsed.payload ?? []

            if isRefresh {
                notifications = newItems
            } else {
                let existingIds = Set(notifications.map(\.id))
                let unique = newItems.filter { !existingIds.contains($0.id) }
                if unique.isEmpty {
                    hasMore = false
                } else {
                    notifications.append(contentsOf: unique)
                }
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.NotificationFeature.errorGeneric(error.localizedDescription)
        }
    }

    @discardableResult
    func markAllAsRead() async -> Bool {
        do {
            try await api.post("/notification/read-all", body: [String: Any]())
        } catch {
            return false
        }
        for index in notifications.indices {
            notifications[index].isRead = true
        }
        return true
    }

    @discardableResult
    func markAsRead(_ id: Int) async -> Bool {
        do {
            try await api.post("/notification/\(id)/read", body: [String: Any]())
        } catch {
            return false
        }
        guard let index = notifications.firstIndex(where: { $0.id == id }) else { return false }
        notifications[index].isRead = true
        return true
    }
}
