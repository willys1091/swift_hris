import SwiftUI

struct LeaveRequestDetailScreen: View {
    let request: LeaveRequest

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                mainCard
                infoCard
                approvalsSection
            }
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.LeaveRequest.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
    }

    private var mainCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                statusBadge
                Spacer()
                Text(DateFormatters.submitted(request.createdAt))
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
            }
            infoBlock(L10n.LeaveRequest.leaveType, request.leaveTypeName ?? "-", valueSize: 16, weight: .semibold)
                .padding(.top, 16)
            infoBlock(L10n.LeaveRequest.date, dateRange, valueSize: 14, weight: .medium)
                .padding(.top, 16)
            infoBlock(L10n.LeaveRequest.reason, request.reason ?? "-", valueSize: 14, weight: .medium)
                .padding(.top, 16)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard()
    }

    private var statusBadge: some View {
        StatusPill(status: request.status, label: request.status == nil ? L10n.LeaveRequest.statusUnknown : nil)
    }

    private func infoBlock(_ label: String, _ value: String, valueSize: CGFloat, weight: Font.Weight) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
            Text(value)
                .appFont(valueSize, weight: weight)
                .foregroundStyle(AppColors.textTitle)
        }
    }

    private var dateRange: String {
        request.periodText
    }

    private var infoCard: some View {
        VStack(spacing: 0) {
            infoRow(
                icon: "clock.fill",
                color: Color(hex: 0x5E8BFF),
                label: L10n.LeaveRequest.duration,
                value: L10n.LeaveRequest.daysCount(request.dayCount ?? 0)
            )
            // Backend lama mengirim "-" saat tidak ada pengganti; jangan tampilkan baris.
            if let substituteName = request.substituteName, !substituteName.isEmpty, substituteName != "-" {
                rowDivider
                infoRow(
                    icon: "person.fill",
                    color: Color(hex: 0x8B5CF6),
                    label: L10n.LeaveRequest.substitute,
                    value: substituteName
                )
            }
            // Lampiran wajib bisa dibuka, bukan sekadar nama berkas: server
            // mengirim URL absolut yang siap dipakai.
            if let attachment = AttachmentItem(
                label: L10n.LeaveRequest.attachment,
                path: request.attachment
            ) {
                rowDivider
                AttachmentRow(item: attachment)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .hrisCard()
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(AppColors.grey.opacity(0.15))
            .frame(height: 1)
            .padding(.vertical, 12)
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
        if let approvals = request.approvals, !approvals.isEmpty {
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
