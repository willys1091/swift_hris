import SwiftUI

struct AttendanceRequestDetailScreen: View {
    let request: AttendanceRequestModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                mainCard
                timeCard
                attachmentCard
                approvalSection
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .navigationTitle(L10n.AttendanceRequest.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
    }

    private var mainCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                statusBadge
                Spacer()
                Text(DateFormatters.full(request.date))
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
            }
            Text(L10n.AttendanceRequest.reason)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
                .padding(.top, 16)
            Text(request.reason ?? "-")
                .appFont(14, weight: .medium)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard()
    }

    private var statusBadge: some View {
        StatusPill(status: request.status, label: request.status == nil ? L10n.AttendanceRequest.statusUnknown : nil)
    }

    private var timeCard: some View {
        VStack(spacing: 0) {
            timeRow(
                icon: "arrow.right.to.line",
                color: Color(hex: 0x36B37E),
                label: L10n.AttendanceRequest.checkIn,
                time: request.checkIn,
                isCheck: request.isCheckIn
            )
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.vertical, 12)
            timeRow(
                icon: "arrow.left.to.line",
                color: AppColors.red,
                label: L10n.AttendanceRequest.checkOut,
                time: request.checkOut,
                isCheck: request.isCheckOut
            )
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.vertical, 12)
            timeRow(
                icon: "paperplane",
                color: Color(hex: 0x8B5CF6),
                label: L10n.Approval.submittedAt,
                time: request.createdAt,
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
                Text(time != nil ? DateFormatters.withTime(time) : (isCheck == true ? L10n.AttendanceRequest.statusPending : "-"))
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Bukti yang dilampirkan pemohon. Sebelumnya tidak pernah ditampilkan
    /// di sini, padahal server sudah mengirim URL-nya.
    @ViewBuilder
    private var attachmentCard: some View {
        let items = [
            AttachmentItem(label: L10n.Core.attachmentIn, path: request.attachmentIn),
            AttachmentItem(label: L10n.Core.attachmentOut, path: request.attachmentOut)
        ].compactMap { $0 }
        if !items.isEmpty {
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        Rectangle()
                            .fill(AppColors.grey.opacity(0.15))
                            .frame(height: 1)
                            .padding(.vertical, 12)
                    }
                    AttachmentRow(item: item)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .hrisCard()
        }
    }

    @ViewBuilder
    private var approvalSection: some View {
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
