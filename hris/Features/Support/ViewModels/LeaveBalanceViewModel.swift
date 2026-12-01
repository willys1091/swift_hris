import Foundation
import Observation

@MainActor
@Observable
final class LeaveBalanceViewModel {
    private let api: ApiService
    private let storage: StorageService

    var balanceList: [LeaveBalanceResponse] = []
    var balanceDetail: LeaveBalanceResponse?
    var isLoading = false
    var errorMessage: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func fetchLeaveBalances() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data = try await api.get("/leave-balance")
            let response = try api.decode(LeaveBalanceListResponse.self, from: data)
            balanceList = response.data ?? []
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Support.unexpectedError(error.localizedDescription)
        }
    }

    @discardableResult
    func fetchLeaveBalanceDetail(_ id: Int) async -> LeaveBalanceResponse? {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data = try await api.get("/leave-balance/\(id)")
            let response = try api.decode(LeaveBalanceDetailResponse.self, from: data)
            balanceDetail = response.data
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Support.unexpectedError(error.localizedDescription)
        }
        return balanceDetail
    }
}
