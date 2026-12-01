import SwiftUI

struct TeamScreen: View {
    @Environment(TeamViewModel.self) private var viewModel
    @Environment(\.scenePhase) private var scenePhase

    @State private var searchText = ""
    @State private var hasAppeared = false
    @State private var selectedMember: TeamMember?
    @State private var snackbarMessage = ""
    @State private var showSnackbar = false
    @State private var pendingSnackbar = false

    private static let skeletonMembers: [TeamMember] = (0..<6).map { index in
        TeamMember(
            id: -1 - index,
            name: "Loading Name",
            designation: "Loading designation",
            department: "Department"
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .background(AppColors.background)
        .hrisRootToolbar()
        .sheet(item: $selectedMember, onDismiss: showPendingSnackbar) { member in
            TeamMemberSheet(member: member, today: viewModel.today)
        }
        .customSnackbar(message: snackbarMessage, type: .error, isPresented: $showSnackbar)
        .task(id: searchText) {
            await searchChanged()
        }
        .onChange(of: viewModel.errorMessage) { _, message in
            guard let message, !viewModel.members.isEmpty else { return }
            snackbarMessage = message
            if selectedMember != nil {
                pendingSnackbar = true
            } else {
                showSnackbar = true
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            refreshIfStale()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            refreshIfStale()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L10n.Team.title)
                .appFont(26, weight: .heavy)
                .foregroundStyle(AppColors.textTitle)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 20)
            TeamSearchField(text: $searchText)
                .padding(.horizontal, 16)
                .padding(.top, 12)
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private var content: some View {
        ScrollView {
            if let message = viewModel.errorMessage, viewModel.members.isEmpty, !viewModel.isLoading {
                PerformanceErrorState(message: message) {
                    await viewModel.refresh()
                }
                .containerRelativeFrame([.horizontal, .vertical])
            } else if showSkeleton {
                memberList(Self.skeletonMembers, interactive: false)
                    .redacted(reason: .placeholder)
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(L10n.Common.loading)
            } else if viewModel.members.isEmpty {
                emptyState
                    .containerRelativeFrame([.horizontal, .vertical])
            } else {
                memberList(viewModel.members, interactive: true)
            }
        }
        .scrollDismissesKeyboard(.immediately)
        .refreshable {
            await viewModel.refresh()
        }
    }

    private func memberList(_ members: [TeamMember], interactive: Bool) -> some View {
        let today = viewModel.today
        return VStack(alignment: .leading, spacing: 8) {
            LazyVStack(spacing: 0) {
                ForEach(Array(members.enumerated()), id: \.element.id) { index, member in
                    if index > 0 {
                        Rectangle()
                            .fill(AppColors.border)
                            .frame(height: 1)
                            .padding(.leading, 72)
                    }
                    TeamMemberRow(member: member, today: today) {
                        selectedMember = member
                    }
                    .onAppear {
                        if interactive && index >= members.count - 3 {
                            loadMore()
                        }
                    }
                }
            }
            .hrisCard()
            if interactive && viewModel.hasMore {
                if viewModel.loadMoreFailed {
                    Button {
                        Task { await viewModel.loadMore(retry: true) }
                    } label: {
                        Label(L10n.Common.retry, systemImage: "arrow.clockwise")
                            .appFont(14, weight: .semibold)
                            .foregroundStyle(AppColors.primaryText)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    ProgressView()
                        .tint(AppColors.primaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .onAppear { loadMore() }
                }
            }
        }
        .padding(EdgeInsets(top: 12, leading: 16, bottom: 24, trailing: 16))
    }

    private var emptyState: some View {
        let isSearching = !viewModel.search.isEmpty
        return EmptyStateView(
            icon: isSearching ? "magnifyingglass" : "person.2",
            color: AppColors.primaryText,
            title: isSearching ? L10n.Team.emptySearchTitle : L10n.Team.emptyAllTitle,
            message: isSearching ? L10n.Team.emptySearchHint : L10n.Team.emptyAllHint
        )
    }

    private var showSkeleton: Bool {
        viewModel.members.isEmpty && (viewModel.isLoading || !viewModel.hasLoaded)
    }

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func searchChanged() async {
        let query = trimmedSearch
        if hasAppeared {
            if query == viewModel.search && (viewModel.hasLoaded || viewModel.isLoading) { return }
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
        }
        hasAppeared = true
        Task { await viewModel.load(search: query) }
    }

    private func loadMore() {
        guard viewModel.hasMore, !viewModel.isLoading, !viewModel.isLoadingMore, !viewModel.loadMoreFailed else { return }
        Task { await viewModel.loadMore() }
    }

    private func refreshIfStale() {
        guard viewModel.isStale, !viewModel.isLoading else { return }
        Task { await viewModel.refresh() }
    }

    private func showPendingSnackbar() {
        guard pendingSnackbar else { return }
        pendingSnackbar = false
        showSnackbar = true
    }
}
