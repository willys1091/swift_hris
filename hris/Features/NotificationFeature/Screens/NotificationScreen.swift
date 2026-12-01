import SwiftUI

private enum NotificationTarget: Hashable {
    case attendance
    case attendanceRequests
    case leaveRequests
    case claims
    case visits
    case news(Int?)
    case performance
    case performanceResult(Int)

    init?(type: String?, referenceId: Int?) {
        switch type?.lowercased() {
        case "attendance": self = .attendance
        case "attendance-request": self = .attendanceRequests
        case "leave-request": self = .leaveRequests
        case "claim-mobile", "claim": self = .claims
        case "visit-attendance": self = .visits
        case "news": self = .news(referenceId)
        case "performance-review": self = .performance
        case "performance-result": self = referenceId.map { .performanceResult($0) } ?? .performance
        default: return nil
        }
    }

    var module: String {
        switch self {
        case .attendance: "attendance"
        case .attendanceRequests: "attendance_request"
        case .leaveRequests: "leave_request"
        case .claims: "claim"
        case .visits: "visit_attendance"
        case .news: "news"
        case .performance, .performanceResult: "performance"
        }
    }
}

struct NotificationScreen: View {
    @Environment(NotificationViewModel.self) private var viewModel
    @Environment(ModuleAccessViewModel.self) private var moduleAccessViewModel

    @State private var isFetchingMore = false
    @State private var showScrollToTop = false
    @State private var isMarkingAll = false
    @State private var target: NotificationTarget?
    @State private var showMarkAllError = false

    var body: some View {
        content
            .background(AppColors.background)
            .navigationTitle(L10n.NotificationFeature.title)
            .navigationBarTitleDisplayMode(.inline)
            .plainBackButton()
            .toolbar {
                if viewModel.hasUnread {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            markAllAsRead()
                        } label: {
                            if isMarkingAll {
                                ProgressView()
                                    .controlSize(.small)
                                    .tint(AppColors.primaryText)
                            } else {
                                Text(L10n.NotificationFeature.readAll)
                                    .appFont(14, weight: .semibold)
                                    .foregroundStyle(AppColors.primaryText)
                            }
                        }
                        .disabled(isMarkingAll)
                        .accessibilityLabel(L10n.NotificationFeature.markAllRead)
                    }
                    .hidingSharedBackground()
                }
            }
            .customSnackbar(message: L10n.NotificationFeature.markAllReadFailed, type: .error, isPresented: $showMarkAllError)
            .navigationDestination(item: $target) { destination($0) }
            .sensoryFeedback(.success, trigger: viewModel.hasUnread) { old, new in old && !new }
            .task {
                await refresh()
            }
    }

    @ViewBuilder
    private var content: some View {
        if let message = viewModel.errorMessage, viewModel.notifications.isEmpty {
            errorState(message)
        } else if viewModel.notifications.isEmpty && !viewModel.isLoading {
            emptyState
        } else {
            notificationList
        }
    }

    private var showSkeleton: Bool {
        viewModel.isLoading && viewModel.notifications.isEmpty
    }

    private var notificationList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    listItems
                }
                .padding(EdgeInsets(top: 16, leading: 16, bottom: 24, trailing: 16))
                .id("top")
            }
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > 300
            } action: { _, shouldShow in
                if showScrollToTop != shouldShow {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showScrollToTop = shouldShow
                    }
                }
            }
            .refreshable {
                await refresh()
            }
            .overlay(alignment: .bottomTrailing) {
                if showScrollToTop {
                    scrollToTopButton(proxy)
                }
            }
        }
    }

    @ViewBuilder
    private var listItems: some View {
        if showSkeleton {
            MonthHeader(title: L10n.NotificationFeature.today)
            VStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { index in
                    if index > 0 { rowDivider }
                    NotificationTile(
                        item: NotificationItem(
                            title: "Loading Title",
                            message: "Loading message...",
                            type: "leave-request"
                        )
                    )
                }
            }
            .hrisCard()
            .redacted(reason: .placeholder)
        } else {
            ForEach(dayGroups) { group in
                MonthHeader(title: group.title)
                    .padding(.top, group.id == dayGroups.first?.id ? 0 : 8)
                VStack(spacing: 0) {
                    ForEach(Array(group.items.enumerated()), id: \.element.id) { index, item in
                        if index > 0 { rowDivider }
                        NotificationTile(item: item) {
                            open(item)
                        }
                        .onAppear {
                            if item.id == viewModel.notifications.last?.id {
                                loadMore()
                            }
                        }
                    }
                }
                .hrisCard()
            }
            listFooter
        }
    }

    @ViewBuilder
    private var listFooter: some View {
        if viewModel.isLoading {
            ProgressView()
                .tint(AppColors.primaryText)
                .frame(maxWidth: .infinity)
                .padding(20)
        } else if !viewModel.hasMore {
            Text(L10n.NotificationFeature.noMoreNotifications)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 0) {
            Image(systemName: "exclamationmark.circle")
                .appFont(48)
                .foregroundStyle(AppColors.red)
            Text(message)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
            Button {
                Task { await refresh() }
            } label: {
                Label(L10n.Common.retry, systemImage: "arrow.clockwise")
                    .appFont(14, weight: .medium)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppColors.primaryText)
            .padding(.top, 16)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "bell.slash",
            color: AppColors.primaryText,
            title: L10n.NotificationFeature.emptyTitle,
            message: L10n.NotificationFeature.emptyMessage
        )
    }

    private func scrollToTopButton(_ proxy: ScrollViewProxy) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.5)) {
                proxy.scrollTo("top", anchor: .top)
            }
        } label: {
            Image(systemName: "arrow.up")
                .appFont(18, weight: .medium)
                .foregroundStyle(AppColors.white)
                .frame(width: 44, height: 44)
                .background(AppColors.primary, in: Circle())
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        }
        .buttonStyle(.pressable)
        .padding(16)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(height: 1)
            .padding(.leading, 64)
    }

    private struct DayGroup: Identifiable {
        let id: String
        let title: String
        let items: [NotificationItem]
    }

    private var dayGroups: [DayGroup] {
        let calendar = Calendar.current
        let keyFormatter = DateFormatter()
        keyFormatter.locale = Locale(identifier: "en_US_POSIX")
        keyFormatter.dateFormat = "yyyy-MM-dd"
        let titleFormatter = DateFormatter()
        titleFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        titleFormatter.dateFormat = "EEEE, d MMM yyyy"

        var groups: [(key: String, title: String, items: [NotificationItem])] = []
        for item in viewModel.notifications {
            let date = item.createdDate
            let key = date.map { keyFormatter.string(from: $0) } ?? "-"
            if let last = groups.last, last.key == key {
                groups[groups.count - 1].items.append(item)
                continue
            }
            let title: String
            if let date, calendar.isDateInToday(date) {
                title = L10n.NotificationFeature.today
            } else if let date, calendar.isDateInYesterday(date) {
                title = L10n.NotificationFeature.yesterday
            } else {
                title = date.map { titleFormatter.string(from: $0) } ?? "-"
            }
            groups.append((key, title, [item]))
        }
        var seen: [String: Int] = [:]
        return groups.map { group in
            let count = seen[group.key, default: 0]
            seen[group.key] = count + 1
            return DayGroup(id: "\(group.key)#\(count)", title: group.title, items: group.items)
        }
    }

    @ViewBuilder
    private func destination(_ target: NotificationTarget) -> some View {
        switch target {
        case .attendance: AttendanceListScreen()
        case .attendanceRequests: AttendanceRequestListScreen()
        case .leaveRequests: LeaveRequestListScreen()
        case .claims: ClaimMobileListScreen()
        case .visits: VisitAttendanceListScreen()
        case .news(let id):
            if let id {
                NewsPushScreen(newsId: id)
            } else {
                NewsListScreen()
            }
        case .performance: PerformanceScreen()
        case .performanceResult(let id): PerformanceResultScreen(resultId: id)
        }
    }

    private func open(_ item: NotificationItem) {
        markAsRead(item)
        let type = item.type?.lowercased()
        if type == "approval" || type == "request" {
            guard MainTabView.showsApproval(moduleAccessViewModel) else { return }
            PushNotificationService.shared.pendingReferenceId = item.referenceId
            PushNotificationService.shared.pendingRoute = .approval
            return
        }
        guard let destination = NotificationTarget(type: item.type, referenceId: item.referenceId),
              moduleAccessViewModel.has(destination.module) else { return }
        target = destination
    }

    private func markAllAsRead() {
        isMarkingAll = true
        Task {
            let success = await viewModel.markAllAsRead()
            isMarkingAll = false
            if !success { showMarkAllError = true }
        }
    }

    private func refresh() async {
        isFetchingMore = false
        await viewModel.fetchNotifications(isRefresh: true)
    }

    private func loadMore() {
        if !viewModel.hasMore || viewModel.isLoading || isFetchingMore { return }
        isFetchingMore = true
        Task {
            await viewModel.fetchNotifications(isRefresh: false, nextCursor: viewModel.nextCursor)
            isFetchingMore = false
        }
    }

    private func markAsRead(_ item: NotificationItem) {
        guard item.isRead == false, let id = item.id else { return }
        Task {
            await viewModel.markAsRead(id)
        }
    }
}
