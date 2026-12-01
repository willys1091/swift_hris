import Observation

@MainActor
@Observable
final class SessionManager {
    var isSessionExpired = false

    func expire() {
        isSessionExpired = true
    }

    func reset() {
        isSessionExpired = false
    }
}
