import SwiftUI

struct ClaimMobileDetailScreen: View {
    let item: ClaimMobile

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                mainCard
                detailsCard
                approvalsSection
            }
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.ClaimMobile.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
    }

    private var mainCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                statusBadge
                Spacer()
                Text(DateFormatters.full(item.purchaseDate))
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
            }
            Text(L10n.ClaimMobile.claimAmount)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .padding(.top, 16)
            Text(CurrencyFormatter.tryFormatRupiah(item.amount))
                .appFont(24, weight: .bold)
                .foregroundStyle(AppColors.primaryText)
                .padding(.top, 4)
            Text(L10n.ClaimMobile.remarks)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .padding(.top, 16)
            Text(item.remarks ?? "-")
                .appFont(14, weight: .medium)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard()
    }

    private var statusBadge: some View {
        StatusPill(status: item.status, label: item.status == nil ? L10n.ClaimMobile.statusUnknown : nil)
    }

    private var detailsCard: some View {
        VStack(spacing: 0) {
            infoRow(
                icon: "iphone",
                color: Color(hex: 0x42A5F5),
                label: L10n.ClaimMobile.phoneNumber,
                value: item.phone ?? "-"
            )
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.vertical, 12)
            infoRow(
                icon: "calendar.badge.clock",
                color: Color(hex: 0x8B5CF6),
                label: L10n.ClaimMobile.period,
                value: DateFormatters.period(item.periodMonth, item.periodYear)
            )
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.vertical, 12)
            infoRow(
                icon: "paperplane",
                color: Color(hex: 0x36B37E),
                label: L10n.Approval.submittedAt,
                value: DateFormatters.withTime(item.createdAt)
            )
            if let attachment = AttachmentItem(
                label: L10n.ClaimMobile.attachment,
                path: item.attachment
            ) {
                Rectangle()
                    .fill(AppColors.grey.opacity(0.15))
                    .frame(height: 1)
                    .padding(.vertical, 12)
                AttachmentRow(item: attachment)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .hrisCard()
    }

    private func infoRow(icon: String, color: Color, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .appFont(18)
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
                Text(value)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private var approvalsSection: some View {
        if let approvals = item.approvals, !approvals.isEmpty {
            ApprovalTimeline(
                approvals: approvals.map { approval in
                    ApprovalTimeline.Entry(
                        userName: approval.userName,
                        status: approval.status,
                        remarks: approval.remarks,
                        approvalDate: approval.approvalDate
                    )
                }
            )
        }
    }
}
