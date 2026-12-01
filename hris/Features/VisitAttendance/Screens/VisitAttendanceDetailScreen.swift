import SwiftUI

struct VisitAttendanceDetailScreen: View {
    let visit: VisitAttendanceModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                mainCard
                timeCard
                attachmentsSection
                approvalSection
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .navigationTitle(L10n.VisitAttendance.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
    }

    private var mainCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                statusBadge
                Spacer()
                Text(DateFormatters.full(visit.date))
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
            }
            field(label: L10n.VisitAttendance.site, value: visit.siteName ?? "-")
            if let address = visit.siteAddress, !address.isEmpty {
                field(label: L10n.VisitAttendance.siteAddress, value: address)
            }
            field(label: L10n.VisitAttendance.reason, value: visit.reason ?? "-")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard()
    }

    private func field(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
            Text(value)
                .appFont(14, weight: .medium)
                .foregroundStyle(AppColors.textTitle)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 16)
    }

    private var statusBadge: some View {
        StatusPill(status: visit.status, label: visit.status == nil ? L10n.VisitAttendance.statusUnknown : nil)
    }

    private var timeCard: some View {
        VStack(spacing: 0) {
            timeRow(
                icon: "arrow.right.to.line",
                color: Color(hex: 0x36B37E),
                label: L10n.VisitAttendance.checkIn,
                time: visit.checkIn,
                isCheck: visit.isCheckIn
            )
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.vertical, 12)
            timeRow(
                icon: "arrow.left.to.line",
                color: AppColors.red,
                label: L10n.VisitAttendance.checkOut,
                time: visit.checkOut,
                isCheck: visit.isCheckOut
            )
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.vertical, 12)
            timeRow(
                icon: "paperplane",
                color: Color(hex: 0x8B5CF6),
                label: L10n.Approval.submittedAt,
                time: visit.createdAt,
                isCheck: nil
            )
        }
        .padding(16)
        .hrisCard()
    }

    private func timeRow(icon: String, color: Color, label: String, time: String?, isCheck: Bool?) -> some View {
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
                Text(time != nil ? DateFormatters.withTime(time) : (isCheck == true ? L10n.VisitAttendance.statusPending : "-"))
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var attachmentFiles: [AttachmentItem] {
        [
            AttachmentItem(label: L10n.VisitAttendance.attachmentIn, path: visit.attachmentIn),
            AttachmentItem(label: L10n.VisitAttendance.attachmentOut, path: visit.attachmentOut)
        ].compactMap { $0 }
    }

    @ViewBuilder
    private var attachmentsSection: some View {
        if !attachmentFiles.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(attachmentFiles.enumerated()), id: \.element.id) { index, file in
                    if index > 0 {
                        Rectangle()
                            .fill(AppColors.grey.opacity(0.15))
                            .frame(height: 1)
                            .padding(.vertical, 12)
                    }
                    AttachmentRow(item: file)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .hrisCard()
        }
    }

    @ViewBuilder
    private var approvalSection: some View {
        if let approvals = visit.approvals, !approvals.isEmpty {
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
