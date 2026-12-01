import SwiftUI

struct DashboardScreen: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(DashboardViewModel.self) private var dashboardViewModel
    @Environment(NewsViewModel.self) private var newsViewModel
    @Environment(NotificationViewModel.self) private var notificationViewModel
    @Environment(ModuleAccessViewModel.self) private var moduleAccessViewModel
    @Environment(ApprovalViewModel.self) private var approvalViewModel
    @Environment(AttendanceViewModel.self) private var attendanceViewModel
    @Environment(PerformanceViewModel.self) private var performanceViewModel
    @Environment(AccountViewModel.self) private var accountViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var isLoading = true
    @State private var revealed = false
    @State private var hasLoaded = false
    @State private var gridWidth: CGFloat = 0

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    staggered(0) { DashboardHeroCard(showsAttendance: moduleAccessViewModel.has("attendance")) }
                    if !quickItems.isEmpty {
                        staggered(1) { quickAccessSection }
                    }
                    staggered(2) { officeSection }
                    if moduleAccessViewModel.has("news") {
                        staggered(3) { companyNewsSection }
                    }
                }
                .padding(EdgeInsets(top: 8, leading: 16, bottom: 24, trailing: 16))
                .redacted(reason: isLoading && showsIntro ? .placeholder : [])
            }
            .refreshable {
                if MainTabView.showsApproval(moduleAccessViewModel) {
                    Task { await approvalViewModel.fetchPendingCount() }
                }
                await handleRefresh()
            }
        }
        .hrisRootToolbar()
        .navigationBarBackButtonHidden(true)
        .task { await initialLoad() }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            Task { await dashboardViewModel.refreshIfDayChanged() }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await dashboardViewModel.refreshIfDayChanged() }
        }
    }

    /// Skeleton dan animasi masuk hanya untuk kunjungan pertama. Sesudahnya
    /// Dashboard harus langsung tampil utuh, karena View ini dibangun ulang
    /// setiap kali tab Home dipilih (lihat MainTabView.resetStack).
    private var showsIntro: Bool {
        !dashboardViewModel.hasLoadedOnce
    }

    private func staggered(_ index: Int, @ViewBuilder content: () -> some View) -> some View {
        content()
            .opacity(!showsIntro || isLoading || revealed ? 1 : 0)
            .offset(y: !showsIntro || isLoading || revealed ? 0 : 20)
            .animation(.easeOut(duration: 0.6).delay(Double(index) * 0.24), value: revealed)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .appFont(17, weight: .bold)
            .foregroundStyle(AppColors.textTitle)
            .accessibilityAddTraits(.isHeader)
    }

    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(L10n.Dashboard.quickAccess)
            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(quickItems) { item in
                    NavigationLink {
                        quickDestination(item.title)
                    } label: {
                        quickCell(item)
                    }
                    .buttonStyle(.pressable)
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 6)
            .hrisCard()
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                gridWidth = width
            }
        }
    }

    private func quickCell(_ item: DashboardQuickItem) -> some View {
        let badge = quickBadge(item)
        return VStack(spacing: 6) {
            Image(systemName: item.icon)
                .appFont(20, weight: .semibold)
                .foregroundStyle(item.color)
                .frame(width: 46, height: 46)
                .background(item.color.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topTrailing) {
                    if badge > 0 {
                        Text(badge > 99 ? "99+" : "\(badge)")
                            .appFont(10.5, weight: .bold)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.white)
                            .padding(.horizontal, 5)
                            .frame(minWidth: 19, minHeight: 19)
                            .background(Color(hex: 0xE53935), in: Capsule())
                            .overlay(Capsule().stroke(AppColors.surface, lineWidth: 1.5))
                            .offset(x: 8, y: -6)
                            .accessibilityLabel("\(badge). \(L10n.Performance.Tip.eBadge)")
                    }
                }
            Text(L10n.Dashboard.quickTitle(item.title))
                .appFont(11.5, weight: .semibold)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity, minHeight: 28, alignment: .top)
        }
        .padding(.horizontal, 2)
        .contentShape(Rectangle())
    }

    private func quickBadge(_ item: DashboardQuickItem) -> Int {
        item.module == "performance" ? performanceViewModel.pendingCount : 0
    }

    private var quickItems: [DashboardQuickItem] {
        DashboardQuickItem.all.filter { moduleAccessViewModel.has($0.module) }
    }

    private var gridColumns: [GridItem] {
        let maxCols = min(max(Int(gridWidth / 90), 4), 8)
        let count = max(quickItems.count, 1)
        let rows = (count + maxCols - 1) / maxCols
        let cols = min(maxCols, max(4, (count + rows - 1) / rows))
        return Array(repeating: GridItem(.flexible(), spacing: 4), count: cols)
    }

    @ViewBuilder
    private func quickDestination(_ title: String) -> some View {
        switch title {
        case "Attendance": AttendanceListScreen()
        case "Log": AttendanceLogScreen()
        case "Attendance Request": AttendanceRequestListScreen()
        case "Leave": LeaveRequestListScreen()
        case "Visit": VisitAttendanceListScreen()
        case "Mobile": ClaimMobileListScreen()
        case "Performance": PerformanceScreen()
        case "News": NewsListScreen()
        default: EmptyView()
        }
    }

    private var officeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(L10n.Dashboard.officeToday)
            DashboardOfficeSection(
                leaves: dashboardViewModel.leaves,
                birthdays: dashboardViewModel.birthdays,
                showsLeave: moduleAccessViewModel.has("leave_request")
            )
        }
    }

    private var companyNewsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            newsHeader
            newsContent
        }
    }

    private var newsHeader: some View {
        HStack {
            sectionTitle(L10n.Dashboard.companyNews)
            Spacer()
            NavigationLink {
                NewsListScreen()
            } label: {
                Text(L10n.Common.seeAll)
                    .appFont(13, weight: .semibold)
                    .foregroundStyle(AppColors.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.primary.opacity(0.08), in: Capsule())
            }
            .buttonStyle(.pressable)
        }
    }

    @ViewBuilder
    private var newsContent: some View {
        let newsList = Array(newsViewModel.latestNews.prefix(3))
        if newsViewModel.isLoading && newsViewModel.latestNews.isEmpty {
            VStack(spacing: 12) {
                DashboardNewsCard.placeholder
                DashboardNewsCard.placeholder
            }
        } else if !newsList.isEmpty {
            VStack(spacing: 12) {
                ForEach(newsList.indices, id: \.self) { index in
                    newsLink(newsList[index])
                }
            }
        } else {
            EmptyStateRow(
                icon: "newspaper",
                color: AppColors.categoryPolicy,
                title: L10n.Dashboard.noNewsTitle,
                hint: L10n.Dashboard.noNewsHint
            )
            .hrisCard()
        }
    }

    private func newsLink(_ item: NewsPayload) -> some View {
        NavigationLink {
            NewsDetailScreen(news: item)
        } label: {
            DashboardNewsCard(item: item)
        }
        .buttonStyle(.pressable)
    }

    private func initialLoad() async {
        guard !hasLoaded else { return }
        hasLoaded = true

        // Kembali ke tab Home: data lama masih tersimpan di ViewModel, jadi
        // tampilkan langsung dan segarkan di belakang - tanpa skeleton 2 detik.
        if dashboardViewModel.hasLoadedOnce {
            isLoading = false
            revealed = true
            async let refresh: Void = handleRefresh()
            async let notifications: Void = notificationViewModel.fetchNotifications(isRefresh: true)
            _ = await (refresh, notifications)
            return
        }

        Task { await refreshNewsIfAvailable() }
        Task { await notificationViewModel.fetchNotifications(isRefresh: true) }
        if accountViewModel.userProfile == nil {
            Task { await accountViewModel.fetchProfile() }
        }
        Task { await refreshPerformanceCountIfAvailable() }
        async let events: Void = dashboardViewModel.fetchDashboardEvents()
        async let access: Void = moduleAccessViewModel.refresh()
        _ = await (events, access)
        isLoading = false
        try? await Task.sleep(for: .milliseconds(50))
        revealed = true
        dashboardViewModel.hasLoadedOnce = true
    }

    private func refreshNewsIfAvailable() async {
        guard moduleAccessViewModel.has("news") else { return }
        await newsViewModel.fetchNews(type: nil)
    }

    private func refreshPerformanceCountIfAvailable() async {
        guard moduleAccessViewModel.has("performance") else { return }
        await performanceViewModel.refreshPendingCount()
    }

    private func handleRefresh() async {
        Task { await refreshPerformanceCountIfAvailable() }
        async let news: Void = refreshNewsIfAvailable()
        async let events: Void = dashboardViewModel.fetchDashboardEvents()
        async let access: Void = moduleAccessViewModel.refresh()
        async let today: Void = refreshTodayIfAvailable()
        async let profile: Void = accountViewModel.fetchProfile()
        _ = await (news, events, access, today, profile)
    }

    private func refreshTodayIfAvailable() async {
        guard moduleAccessViewModel.has("attendance") else { return }
        await attendanceViewModel.fetchToday()
    }
}
