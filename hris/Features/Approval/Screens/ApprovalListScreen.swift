import SwiftUI

struct ApprovalListScreen: View {
    @Environment(ApprovalViewModel.self) private var viewModel

    @State private var selectedFilter = "All"
    @State private var detailItem: Approval?
    @State private var responseRoute: ApprovalResponseRoute?
    @State private var successMessage = ""
    @State private var showSuccess = false

    private static let filters = [
        "All",
        "Attendance Request",
        "Leave Request",
        "Claim Mobile",
        "Visit Attendance"
    ]

    var body: some View {
        VStack(spacing: 0) {
            filterSection
            listSection
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Approval.listTitle)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $detailItem) { item in
            ApprovalDetailScreen(item: item)
        }
        .navigationDestination(item: $responseRoute) { route in
            ApprovalResponseScreen(
                actId: route.actId,
                modul: route.modul,
                actionType: route.actionType,
                title: route.title,
                requester: route.requester
            ) { message in
                successMessage = message
                showSuccess = true
            }
        }
        .customSnackbar(message: successMessage, type: .success, isPresented: $showSuccess)
        .task {
            await viewModel.fetchApprovals(isRefresh: true)
        }
    }

    private var filterSection: some View {
        filterChips
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 8)
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.filters, id: \.self) { filter in
                    filterChip(filter)
                }
            }
        }
        .frame(height: 38)
    }

    private func filterChip(_ label: String) -> some View {
        FilterChip(title: L10n.Approval.filterLabel(label), isSelected: selectedFilter == label) {
            selectedFilter = label
        }
    }

    private var listSection: some View {
        ScrollView {
            if !showSkeleton && filteredApprovals.isEmpty {
                emptyState
                    .containerRelativeFrame([.horizontal, .vertical])
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(displayItems) { item in
                        ApprovalCard(
                            item: item,
                            onTap: { detailItem = item },
                            onApprove: { navigateAction(item, type: "Approve") },
                            onReject: { navigateAction(item, type: "Reject") }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .redacted(reason: showSkeleton ? .placeholder : [])
                .allowsHitTesting(!showSkeleton)
            }
        }
        .refreshable {
            await viewModel.fetchApprovals(isRefresh: true)
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "checkmark.seal",
            color: AppColors.primaryText,
            title: L10n.Approval.emptyTitle,
            message: L10n.Approval.emptyMessage
        )
    }

    private var showSkeleton: Bool {
        viewModel.isLoading && viewModel.allApprovals.isEmpty
    }

    private var displayItems: [Approval] {
        showSkeleton ? skeletonItems : filteredApprovals
    }

    private var skeletonItems: [Approval] {
        (0..<5).map { index in
            Approval(
                headerId: index,
                module: "loading",
                requester: "Loading",
                createdAt: "2025-01-01",
                acts: []
            )
        }
    }

    private var filteredApprovals: [Approval] {
        viewModel.allApprovals.filter { item in
            let module = item.module?.lowercased() ?? ""
            return selectedFilter == "All"
                || (selectedFilter == "Attendance Request" && module.contains("attendance_request"))
                || (selectedFilter == "Leave Request" && module.contains("leave"))
                || (selectedFilter == "Claim Mobile" && module.contains("claim"))
                || (selectedFilter == "Visit Attendance" && module.contains("visit_attendance"))
        }
    }

    private func navigateAction(_ item: Approval, type: String) {
        let isApprove = type == "Approve"
        let act = item.acts?.first { act in
            if isApprove {
                return act.apvStatus == "approve"
                    || (act.name?.lowercased().contains("approve") ?? false)
            }
            return act.apvStatus == "decline"
                || (act.name?.lowercased().contains("reject") ?? false)
        }
        guard let actId = act?.id else { return }
        responseRoute = ApprovalResponseRoute(
            actId: actId,
            modul: item.module ?? "",
            actionType: type,
            title: item.formattedModule,
            requester: item.requester
        )
    }
}
