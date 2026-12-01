import SwiftUI

struct ClaimMobileListScreen: View {
    private struct StatusOption: Identifiable {
        let label: String
        let value: String?
        var id: String { label }

        var displayLabel: String {
            switch label {
            case "All": L10n.ClaimMobile.filterAll
            case "Active": L10n.ClaimMobile.filterActive
            case "Approved": L10n.ClaimMobile.filterApproved
            case "Rejected": L10n.ClaimMobile.filterRejected
            default: label
            }
        }
    }

    private static let statusOptions: [StatusOption] = [
        StatusOption(label: "All", value: nil),
        StatusOption(label: "Active", value: "active"),
        StatusOption(label: "Approved", value: "approved"),
        StatusOption(label: "Rejected", value: "rejected")
    ]

    @Environment(ClaimMobileViewModel.self) private var viewModel

    @State private var selectedStatus = "All"
    @State private var isFetchingMore = false
    @State private var selectedItem: ClaimMobile?
    @State private var itemPendingDelete: ClaimMobile?
    @State private var showDeleteConfirm = false
    @State private var showDeleteSuccess = false
    @State private var deleteErrorMessage = ""
    @State private var showDeleteError = false

    var body: some View {
        VStack(spacing: 0) {
            filters
            listContent
        }
        .background(AppColors.background)
        .navigationTitle(L10n.ClaimMobile.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .overlay(alignment: .bottomTrailing) { addButton }
        .navigationDestination(item: $selectedItem) { item in
            ClaimMobileDetailScreen(item: item)
        }
        .successDialog(
            isPresented: $showDeleteSuccess,
            title: L10n.ClaimMobile.successTitle,
            message: L10n.ClaimMobile.deleteSuccessMessage
        )
        .customSnackbar(message: deleteErrorMessage, type: .error, isPresented: $showDeleteError)
        .task {
            await viewModel.setFilters(status: nil, date: nil, refetch: false)
            await viewModel.fetchMobiles(isRefresh: true)
        }
    }

    private var filtered: [ClaimMobile] {
        viewModel.allMobiles
    }

    private var showSkeleton: Bool {
        viewModel.isLoading && viewModel.allMobiles.isEmpty
    }

    @ViewBuilder
    private var listContent: some View {
        if showSkeleton {
            skeletonList
        } else if filtered.isEmpty {
            emptyState
        } else {
            claimList
        }
    }

    private var filters: some View {
        statusChips
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 8, trailing: 16))
    }

    private var statusChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.statusOptions) { option in
                    chip(option)
                }
            }
        }
        .frame(height: 38)
    }

    private func chip(_ option: StatusOption) -> some View {
        FilterChip(title: option.displayLabel, isSelected: selectedStatus == option.label) {
            selectedStatus = option.label
            Task { await viewModel.setFilters(status: option.value) }
        }
    }

    private var claimList: some View {
        List {
            ForEach(MonthGrouping.group(filtered, date: \.purchaseDay)) { group in
                MonthHeader(title: group.title)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 10, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                ForEach(group.items) { item in
                    ClaimMobileCard(item: item)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedItem = item }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if AppStatus.canDeleteClaim(item.status) {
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
                        if item.id == filtered.last?.id {
                            loadMore()
                        }
                    }
                }
            }
            listFooter
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .contentMargins(.vertical, 8, for: .scrollContent)
        .refreshable {
            await viewModel.fetchMobiles(isRefresh: true)
        }
        .alert(L10n.ClaimMobile.deleteClaimTitle, isPresented: $showDeleteConfirm) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Common.delete, role: .destructive) {
                if let item = itemPendingDelete { removeItem(item.id) }
            }
        } message: {
            Text(L10n.ClaimMobile.deleteConfirmMessage)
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
            Text(L10n.ClaimMobile.noMoreClaims)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
    }

    private var skeletonList: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(0..<3, id: \.self) { _ in
                    ClaimMobileCard(
                        item: ClaimMobile(
                            id: 0,
                            phone: "000",
                            purchaseDate: "2025-01-01",
                            amount: "0",
                            remarks: "Loading",
                            status: "active"
                        )
                    )
                    .redacted(reason: .placeholder)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "iphone.gen3",
            color: AppColors.quickMobile,
            title: L10n.ClaimMobile.emptyTitle,
            message: L10n.ClaimMobile.emptyMessage
        )
    }

    private var addButton: some View {
        AddFloatingButton(label: L10n.Core.a11yNewRequest) {
            ClaimMobileFormScreen()
        }
    }

    private func loadMore() {
        if !viewModel.hasMore || viewModel.isLoading || isFetchingMore { return }
        isFetchingMore = true
        Task {
            await viewModel.fetchMobiles(isRefresh: false, nextCursor: viewModel.nextCursor)
            isFetchingMore = false
        }
    }

    private func removeItem(_ id: Int) {
        Task {
            let success = await viewModel.deleteMobile(id)
            if success {
                showDeleteSuccess = true
            } else {
                deleteErrorMessage = viewModel.errorMessage ?? L10n.ClaimMobile.deleteFailedFallback
                showDeleteError = true
            }
        }
    }
}
