import SwiftUI

private enum MainTab: Hashable {
    case home
    case team
    case approval
    case account
    case create
}

struct MainTabView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    @Environment(ModuleAccessViewModel.self) private var moduleAccessViewModel
    @Environment(ApprovalViewModel.self) private var approvalViewModel
    @Environment(AccountViewModel.self) private var accountViewModel
    @Environment(LanguageManager.self) private var languageManager

    private static let approvableModules = [
        "attendance_request",
        "leave_request",
        "claim",
        "loan"
    ]

    @State private var tab = MainTab.home
    @State private var homePath = NavigationPath()
    @State private var stackResets: [MainTab: Int] = [:]
    @State private var push = PushNotificationService.shared
    @State private var quickCreateFan = QuickCreateFanState()

    var body: some View {
        TabView(selection: tabSelection) {
            Tab(L10n.Core.navHome, systemImage: "house.fill", value: MainTab.home) {
                NavigationStack(path: $homePath) {
                    DashboardScreen()
                        .navigationDestination(for: AttendanceWidgetRoute.self) { route in
                            switch route {
                            case .attendance: AttendanceListScreen()
                            case .clockIn: LiveAttendanceScreen(type: "Clock In")
                            case .clockOut: LiveAttendanceScreen(type: "Clock Out")
                            }
                        }
                        .navigationDestination(for: PushRoute.self) { route in
                            switch route {
                            case .notification: NotificationScreen()
                            case .approval: ApprovalListScreen()
                            case .attendanceRequest: AttendanceRequestListScreen()
                            case .leaveRequest: LeaveRequestListScreen()
                            case .claimMobile: ClaimMobileListScreen()
                            case .visitAttendance: VisitAttendanceListScreen()
                            case .news: NewsListScreen()
                            case .performanceReview: PerformanceScreen()
                            case .performanceResult: PerformanceScreen(initialTab: .results)
                            }
                        }
                        .navigationDestination(for: PerformanceResultRoute.self) { route in
                            PerformanceResultScreen(resultId: route.id)
                        }
                        .navigationDestination(for: NewsRoute.self) { route in
                            NewsPushScreen(newsId: route.id)
                        }
                        .navigationDestination(for: QuickCreateRoute.self) { route in
                            route.destination
                        }
                }
                .id(stackReset(.home))
            }
            Tab(L10n.Core.navTeam, systemImage: "person.2.fill", value: MainTab.team) {
                NavigationStack {
                    TeamScreen()
                }
                .id(stackReset(.team))
            }
            if !quickCreateRoutes.isEmpty {
                Tab(value: MainTab.create) {
                    Color.clear
                } label: {
                    Image(uiImage: colorScheme == .dark ? QuickCreateTabIcon.dark : QuickCreateTabIcon.light)
                        .renderingMode(.original)
                        .accessibilityLabel(L10n.Core.newRequest)
                }
            }
            if showApproval {
                Tab(L10n.Core.navApproval, systemImage: "checkmark.seal.fill", value: MainTab.approval) {
                    NavigationStack {
                        ApprovalListScreen()
                    }
                    .id(stackReset(.approval))
                }
                .badge(approvalViewModel.pendingBadge)
            }
            Tab(L10n.Core.navAccount, systemImage: "person.fill", value: MainTab.account) {
                NavigationStack {
                    AccountScreen()
                }
                .id(stackReset(.account))
            }
        }
        .tint(AppColors.primaryText)
        .overlay {
            if quickCreateFan.isPresented {
                QuickCreateFan(state: quickCreateFan, routes: quickCreateRoutes, onSelect: openCreate)
            }
        }
        .task(id: languageManager.language) {
            await accountViewModel.syncLocale(languageManager.language.rawValue)
        }
        .task {
            openPendingRoute()
            openPendingPushRoute()
            refreshPendingCount()
            await PushNotificationService.shared.start()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            openPendingRoute()
            openPendingPushRoute()
            refreshPendingCount()
        }
        .onChange(of: tab) { _, _ in
            refreshPendingCount()
        }
        // Hak akses modul baru terisi setelah refresh dari server, jadi tab
        // Approval bisa muncul belakangan - ambil angkanya saat itu juga.
        .onChange(of: showApproval) { _, _ in
            refreshPendingCount()
        }
        .onChange(of: push.pendingRoute) { _, route in
            guard route != nil else { return }
            openPendingPushRoute()
        }
    }

    private var quickCreateRoutes: [QuickCreateRoute] {
        QuickCreateRoute.available(moduleAccessViewModel)
    }

    private func openCreate(_ route: QuickCreateRoute) {
        resetStack(.home)
        tab = .home
        homePath.append(route)
    }

    private var showApproval: Bool {
        Self.showsApproval(moduleAccessViewModel)
    }

    static func showsApproval(_ access: ModuleAccessViewModel) -> Bool {
        approvableModules.contains { access.has($0) }
    }

    private func refreshPendingCount() {
        guard showApproval else { return }
        Task { await approvalViewModel.fetchPendingCount() }
    }

    /// Memilih tab selalu memperlihatkan layar akar tab itu, bukan layar anak
    /// yang tadi terbuka di sana.
    ///
    /// Mengosongkan `homePath` saja tidak cukup: hampir semua push di app ini
    /// memakai NavigationLink berbasis view (Dashboard -> Attendance Request,
    /// list -> detail) yang tidak pernah tercatat di NavigationPath, jadi
    /// path-nya kosong sementara layarnya tetap tertumpuk. Mengganti identitas
    /// NavigationStack membangun ulang stack-nya, sehingga kembali ke akar
    /// apa pun jenis push-nya.
    private var tabSelection: Binding<MainTab> {
        Binding(
            get: { tab },
            set: { selected in
                // Hanya saat tab benar-benar berganti. Ikut menangani penulisan
                // nilai yang sama akan menabrak rute deep link: rute itu men-set
                // `tab` langsung lalu mengisi `homePath`, dan TabView bisa
                // menulis balik nilai yang sama sesudahnya - path-nya ikut
                // terhapus dan layar tujuan notifikasi ter-pop.
                guard selected != tab else { return }
                if selected == .create {
                    quickCreateFan.present()
                    return
                }
                resetStack(selected)
                tab = selected
            }
        )
    }

    private func stackReset(_ target: MainTab) -> Int {
        stackResets[target] ?? 0
    }

    private func resetStack(_ target: MainTab) {
        if target == .home { homePath = NavigationPath() }
        stackResets[target] = stackReset(target) + 1
    }

    private func openPendingPushRoute() {
        guard let route = push.pendingRoute else { return }
        push.pendingRoute = nil
        quickCreateFan.reset()
        let referenceId = push.pendingReferenceId
        push.pendingReferenceId = nil

        if route == .approval {
            if showApproval {
                resetStack(.approval)
                tab = .approval
            }
            return
        }

        // Bangun ulang stack Home dulu supaya layar tujuan notifikasi tidak
        // menumpuk di atas layar anak yang mungkin masih terbuka di tab Home.
        resetStack(.home)
        tab = .home
        homePath.append(route)
        if route == .performanceResult, let referenceId {
            homePath.append(PerformanceResultRoute(id: referenceId))
        }
        if route == .news, let referenceId {
            homePath.append(NewsRoute(id: referenceId))
        }
    }

    private func openPendingRoute() {
        guard let route = AttendanceWidgetStore.consumePendingRoute() else { return }
        quickCreateFan.reset()

        resetStack(.home)
        tab = .home
        homePath.append(AttendanceWidgetRoute.attendance)
        if route != .attendance {
            homePath.append(route)
        }
    }
}
