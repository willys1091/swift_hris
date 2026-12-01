import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var isAuthenticated = false
    var currentUser: AuthUser?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
        checkAuthStatus()
    }

    func checkAuthStatus() {
        guard let token = storage.getToken(), !token.isEmpty else {
            isAuthenticated = false
            currentUser = nil
            return
        }
        isAuthenticated = true
        if let userData = storage.getUserData() {
            currentUser = AuthUser(json: userData)
        }
    }

    func login(email: String, password: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let data = try await api.post("/login", body: ["email": email, "password": password])
            guard let response = try? JSONDecoder().decode(AuthResponse.self, from: data) else {
                errorMessage = L10n.Auth.errorInvalidResponse
                return false
            }
            guard let payload = response.payload else {
                errorMessage = response.message ?? L10n.Auth.errorFetchUser
                return false
            }
            guard let token = payload.token else {
                errorMessage = L10n.Auth.errorTokenNotFound
                return false
            }
            storage.saveToken(token)
            storage.saveUserData(payload.toJson())
            currentUser = payload
            isAuthenticated = true
            Task { await PushNotificationService.shared.start() }
            return true
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = L10n.Auth.errorUnexpected
            return false
        }
    }

    /// Minta link reset kata sandi ke email. Mengembalikan pesan sukses dari
    /// server, atau nil bila gagal (alasannya di errorMessage).
    ///
    /// Server sengaja menjawab sama untuk email terdaftar maupun tidak (supaya
    /// tidak bisa dipakai mengecek email karyawan), jadi sukses di sini berarti
    /// permintaannya diterima, bukan bahwa emailnya pasti terdaftar.
    func forgotPassword(email: String) async -> String? {
        errorMessage = nil
        do {
            let data = try await api.post("/forgot-password", body: ["email": email])
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            return (json?["message"] as? String) ?? L10n.Auth.resetLinkSent
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            return nil
        } catch {
            errorMessage = L10n.Auth.errorUnexpected
            return nil
        }
    }

    func logout() {
        Task { await PushNotificationService.shared.unregisterToken() }
        storage.clearAll()
        isAuthenticated = false
        currentUser = nil
    }
}
