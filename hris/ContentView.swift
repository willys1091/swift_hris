import SwiftUI

enum RootPhase {
    case splash
    case updateRequired
    case login
    case main
}

struct RootToast: Equatable {
    let id: UUID
    let message: String
    let type: SnackbarType
    let duration: Double
}

struct RootView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(SessionManager.self) private var sessionManager
    @Environment(AttendanceViewModel.self) private var attendanceViewModel
    @Environment(AttendanceRequestViewModel.self) private var attendanceRequestViewModel
    @Environment(LeaveRequestViewModel.self) private var leaveRequestViewModel
    @Environment(TeamViewModel.self) private var teamViewModel

    @State private var phase = RootPhase.splash
    @State private var updatePayload: AppVersionPayload?
    @State private var updateCurrentVersion = ""
    @State private var connectivity = ConnectivityMonitor()
    @State private var toast: RootToast?

    var body: some View {
        ZStack {
            phaseContent
                .transition(.opacity)
        }
        .animation(.easeIn(duration: 0.6), value: phase)
        .overlay(alignment: .bottom) {
            toastOverlay
        }
        .animation(.easeInOut(duration: 0.25), value: toast)
        .onChange(of: sessionManager.isSessionExpired) { _, expired in
            handleSessionExpired(expired)
        }
        .onChange(of: authViewModel.isAuthenticated) { _, isAuthenticated in
            handleAuthChange(isAuthenticated)
        }
        .task {
            startConnectivityMonitoring()
        }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch phase {
        case .splash:
            SplashScreen(onFinished: handleSplashOutcome)
        case .updateRequired:
            if let updatePayload {
                UpdateRequiredScreen(payload: updatePayload, currentVersion: updateCurrentVersion)
            }
        case .login:
            NavigationStack {
                LoginScreen()
            }
        case .main:
            MainTabView()
        }
    }

    @ViewBuilder
    private var toastOverlay: some View {
        if let toast {
            CustomSnackbar(message: toast.message, type: toast.type)
                .id(toast.id)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .task(id: toast.id) {
                    try? await Task.sleep(for: .seconds(toast.duration))
                    guard !Task.isCancelled else { return }
                    dismissToast(toast.id)
                }
        }
    }

    private func handleSplashOutcome(_ outcome: SplashOutcome) {
        switch outcome {
        case .updateRequired(let payload, let currentVersion):
            updatePayload = payload
            updateCurrentVersion = currentVersion
            phase = .updateRequired
        case .completed:
            authViewModel.checkAuthStatus()
            phase = authViewModel.isAuthenticated ? .main : .login
        }
    }

    private func handleSessionExpired(_ expired: Bool) {
        guard expired else { return }
        authViewModel.logout()
        showToast(
            L10n.Core.sessionExpired,
            type: .error,
            duration: 3
        )
        sessionManager.reset()
    }

    private func handleAuthChange(_ isAuthenticated: Bool) {
        if isAuthenticated {
            if phase == .login {
                // Login baru selalu mulai dengan view model kosong, apa pun
                // jalur logout sebelumnya (tombol keluar, sesi habis, ganti
                // kata sandi), supaya data user sebelumnya tidak ikut tampil.
                dependencies.startNewSession()
                phase = .main
            }
            return
        }

        attendanceViewModel.resetSession()
        attendanceRequestViewModel.reset()
        leaveRequestViewModel.reset()
        teamViewModel.reset()
        AttendanceWidgetStore.clear()
        if phase == .main {
            phase = .login
        }
    }

    private func startConnectivityMonitoring() {
        connectivity.onStatusChange = { offline in
            showToast(
                offline
                    ? L10n.Core.offline
                    : L10n.Core.backOnline,
                type: offline ? .error : .success,
                duration: offline ? 10 : 3
            )
        }
        connectivity.start()
    }

    private func showToast(_ message: String, type: SnackbarType, duration: Double) {
        toast = RootToast(id: UUID(), message: message, type: type, duration: duration)
    }

    private func dismissToast(_ id: UUID) {
        guard toast?.id == id else { return }
        toast = nil
    }
}
