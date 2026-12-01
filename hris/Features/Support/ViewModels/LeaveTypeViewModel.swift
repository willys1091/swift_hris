import Foundation
import Observation

@MainActor
@Observable
final class LeaveTypeViewModel {
    private let api: ApiService
    private let storage: StorageService

    var leaveTypes: [LeaveType] = []
    var weekendDays: [String] = ["saturday", "sunday"]
    var holidays: [HolidayRange] = []
    var isLoading = false
    var errorMessage: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func fetchAllLeaveTypes() async {
        if isLoading { return }

        isLoading = true
        errorMessage = nil
        leaveTypes = []
        defer {
            leaveTypes.sort { $0.name.lowercased() < $1.name.lowercased() }
            isLoading = false
        }

        do {
            var cursor: String?
            var hasMore = true

            while hasMore {
                var params: [String: Any] = ["limit": 50]
                if let cursor { params["cursor"] = cursor }

                let data = try await api.get("/leave-type", query: params)
                let parsed = try api.decode(LeaveTypeResponse.self, from: data)

                if let items = parsed.data {
                    leaveTypes.append(contentsOf: items)
                }

                if let days = parsed.meta?.weekendDays {
                    weekendDays = days
                }

                if let ranges = parsed.meta?.holidays {
                    holidays = ranges
                }

                cursor = parsed.meta?.nextCursor
                hasMore = parsed.meta?.hasMore ?? false
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Support.unexpectedError(error.localizedDescription)
        }
    }
}
