import SwiftUI

struct VisitAttendanceListScreen: View {
    @Environment(VisitAttendanceViewModel.self) private var viewModel

    @State private var selectedStatus = "All"
    @State private var isFetchingMore = false
    @State private var selectedVisit: VisitAttendanceModel?
    @State private var itemPendingDelete: VisitAttendanceModel?
    @State private var showDeleteConfirm = false
    @State private var showDeleteSuccess = false
    @State private var showErrorSnackbar = false
    @State private var snackbarMessage = ""

    private static let statusOptions: [(label: String, value: String?)] = [
        ("All", nil),
        ("Active", "active"),
        ("Approved", "approved"),
        ("Rejected", "rejected")
    ]

    var body: some View {
        VStack(spacing: 0) {
            filterSection
            contentSection
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .overlay(alignment: .bottomTrailing) { addButton }
        .navigationTitle(L10n.VisitAttendance.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .navigationDestination(item: $selectedVisit) { visit in
            VisitAttendanceDetailScreen(visit: visit)
        }
        .successDialog(
            isPresented: $showDeleteSuccess,
            title: L10n.VisitAttendance.successTitle,
            message: L10n.VisitAttendance.deleteSuccessMessage
        )
        .customSnackbar(message: snackbarMessage, type: .error, isPresented: $showErrorSnackbar)
        .task {
            await viewModel.setFilters(status: nil, date: nil, refetch: false)
            isFetchingMore = false
            await viewModel.fetchVisitAttendances(isRefresh: true)
        }
    }

    private var filteredVisits: [VisitAttendanceModel] {
        viewModel.allVisits
    }

    private var showSkeleton: Bool {
        viewModel.isLoading && viewModel.allVisits.isEmpty
    }

    @ViewBuilder
    private var contentSection: some View {
        if showSkeleton {
            skeletonList
        } else if filteredVisits.isEmpty {
            emptyState
        } else {
            visitList
        }
    }

    private var filterSection: some View {
        statusChips
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 8, trailing: 16))
    }

    private var statusChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.statusOptions, id: \.label) { option in
                    chip(option.label, value: option.value)
                }
            }
        }
        .frame(height: 38)
    }

    private static func displayLabel(for label: String) -> String {
        switch label {
        case "All": L10n.VisitAttendance.filterAll
        case "Active": L10n.VisitAttendance.filterActive
        case "Approved": L10n.VisitAttendance.filterApproved
        case "Rejected": L10n.VisitAttendance.filterRejected
        default: label
        }
    }

    private func chip(_ label: String, value: String?) -> some View {
        FilterChip(title: Self.displayLabel(for: label), isSelected: selectedStatus == label) {
            selectedStatus = label
            Task { await viewModel.setFilters(status: value, refetch: true) }
        }
    }

    private var skeletonList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(0..<3, id: \.self) { _ in
                    VisitAttendanceCard(
                        item: VisitAttendanceModel(
                            id: 0,
                            siteName: L10n.Common.loading,
                            date: "2025-01-01",
                            reason: L10n.Common.loading,
                            status: "active"
                        )
                    )
                }
            }
            .padding(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
        .redacted(reason: .placeholder)
    }

    private var visitList: some View {
        List {
            ForEach(MonthGrouping.group(filteredVisits, date: \.visitDay)) { group in
                MonthHeader(title: group.title)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 10, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                ForEach(group.items) { item in
                    VisitAttendanceCard(item: item)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedVisit = item }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if AppStatus.canDeleteVisit(item.status) {
                                Button(role: .destructive) {
                                    itemPendingDelete = item
                                    showDeleteConfirm = true
                                } label: {
                                    Label(L10n.Common.delete, systemImage: "trash.fill")
                                }
                                .tint(.red)
                            }
                        }
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 12, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .onAppear {
                        if item.id == filteredVisits.last?.id {
                            loadMore()
                        }
                    }
                }
            }
            listFooter
                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.top, 8, for: .scrollContent)
        .refreshable {
            isFetchingMore = false
            await viewModel.fetchVisitAttendances(isRefresh: true)
        }
        .alert(L10n.VisitAttendance.deleteVisitTitle, isPresented: $showDeleteConfirm) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Common.delete, role: .destructive) {
                if let item = itemPendingDelete { removeItem(item.id) }
            }
        } message: {
            Text(L10n.VisitAttendance.deleteConfirmMessage)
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
            Text(L10n.VisitAttendance.noMoreVisits)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "mappin.and.ellipse",
            color: AppColors.quickVisit,
            title: L10n.VisitAttendance.emptyTitle,
            message: L10n.VisitAttendance.emptyMessage
        )
    }

    private var addButton: some View {
        AddFloatingButton(label: L10n.Core.a11yNewRequest) {
            VisitAttendanceFormScreen()
        }
    }

    private func removeItem(_ id: Int) {
        Task {
            let success = await viewModel.deleteVisit(id)
            if success {
                showDeleteSuccess = true
            } else {
                snackbarMessage = viewModel.errorMessage ?? L10n.VisitAttendance.deleteFailedFallback
                showErrorSnackbar = true
            }
        }
    }

    private func loadMore() {
        guard viewModel.hasMore, !viewModel.isLoading, !isFetchingMore else { return }
        isFetchingMore = true
        Task {
            await viewModel.fetchVisitAttendances(isRefresh: false, nextCursor: viewModel.nextCursor)
            isFetchingMore = false
        }
    }
}
