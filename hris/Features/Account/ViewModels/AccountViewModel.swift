import Foundation
import Observation

@MainActor
@Observable
final class AccountViewModel {
    private let api: ApiService
    private let storage: StorageService

    var userProfile: AccountPayload?
    var isLoading = false
    var errorMessage: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func syncLocale(_ code: String) async {
        _ = try? await api.post("/locale", body: ["locale": code] as [String: Any])
    }

    func fetchProfile() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let data = try await api.get("/me")
            let response = try api.decode(AccountResponse.self, from: data)
            userProfile = response.payload
        } catch {
            errorMessage = L10n.AccountScreens.loadProfileFailed
        }
    }

    func changePassword(
        currentPassword: String,
        newPassword: String,
        confirmPassword: String
    ) async -> Bool {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await api.post(
                "/change-password",
                body: [
                    "current_password": currentPassword,
                    "new_password": newPassword,
                    "new_password_confirmation": confirmPassword
                ]
            )
            return true
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = L10n.AccountScreens.unexpectedError(error.localizedDescription)
            return false
        }
    }
}
