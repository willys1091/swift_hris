import SwiftUI

struct ApprovalCard: View {
    let item: Approval
    let onTap: () -> Void
    let onApprove: () -> Void
    let onReject: () -> Void

    private struct InfoRowData {
        let icon: String
        let label: String
        let value: String
    }

    var body: some View {
        CustomCard {
            VStack(alignment: .leading, spacing: 0) {
                headerRow
                moduleInfo
                timestampRow
                if item.isPending {
                    actionRow
                }
            }
            .padding(16)
        }
        .contentShape(RoundedRectangle(cornerRadius: 20))
        .onTapGesture(perform: onTap)
    }

    private var headerRow: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(typeColor.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: typeIcon)
                    .appFont(20)
                    .foregroundStyle(typeColor)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.requester ?? L10n.Approval.unknown)
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(1)
                Text(item.formattedModule)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            statusChip
        }
    }

    private var statusChip: some View {
        StatusPill(status: item.status, label: L10n.Approval.statusLabel(item.status))
    }

    @ViewBuilder
    private var moduleInfo: some View {
        let rows = infoRows
        if !rows.isEmpty {
            VStack(spacing: 0) {
                ForEach(rows.indices, id: \.self) { index in
                    infoRow(rows[index])
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(typeColor.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(typeColor.opacity(0.1))
            )
            .padding(.top, 12)
        }
    }

    private func infoRow(_ row: InfoRowData) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: row.icon)
                .appFont(14)
                .foregroundStyle(typeColor.opacity(0.7))
            Text(row.label)
                .appFont(11)
                .foregroundStyle(AppColors.textBody.opacity(0.6))
                .frame(width: 100, alignment: .leading)
            Text(row.value)
                .appFont(11, weight: .semibold)
                .foregroundStyle(AppColors.textTitle)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 3)
    }

    private var timestampRow: some View {
        HStack(spacing: 4) {
            Image(systemName: "clock")
                .appFont(14)
                .foregroundStyle(AppColors.grey.opacity(0.6))
            Text(item.createdAt ?? "-")
                .appFont(12)
                .foregroundStyle(AppColors.grey)
            if item.hasAttachment {
                Spacer()
                attachmentChip
            }
        }
        .padding(.top, 10)
    }

    /// Penanda lampiran di daftar: tanpa ini approver harus membuka detail
    /// satu per satu untuk tahu ada bukti atau tidak.
    private var attachmentChip: some View {
        HStack(spacing: 4) {
            Image(systemName: "paperclip")
                .appFont(11)
            Text(L10n.Core.attachment)
                .appFont(11, weight: .semibold)
        }
        .foregroundStyle(AppColors.primaryText)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(AppColors.primary.opacity(0.08), in: Capsule())
    }

    private var actionRow: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(AppColors.grey.opacity(0.12))
                .frame(height: 1)
                .padding(.top, 12)
            HStack(spacing: 8) {
                Spacer()
                Button(action: onReject) {
                    Text(L10n.Approval.reject)
                        .appFont(14, weight: .medium)
                        .foregroundStyle(AppColors.red)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.pressable)
                Button(action: onApprove) {
                    Text(L10n.Approval.approve)
                        .appFont(14, weight: .medium)
                        .foregroundStyle(AppColors.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color(hex: 0x36B37E), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.pressable)
            }
            .padding(.top, 8)
        }
    }

    private var infoRows: [InfoRowData] {
        let module = item.module?.lowercased() ?? ""
        guard let data = item.detail, !data.isEmpty else { return [] }
        var rows: [InfoRowData] = []

        if module.contains("visit_attendance") {
            if let site = data.site {
                rows.append(InfoRowData(icon: "mappin.and.ellipse", label: L10n.Approval.site, value: site))
            }
            rows.append(InfoRowData(
                icon: "clock",
                label: L10n.Approval.checkInOut,
                value: "\(DateFormatters.timeOnly(data.checkIn)) - \(DateFormatters.timeOnly(data.checkOut))"
            ))
            if let reason = data.reason {
                rows.append(InfoRowData(icon: "note.text", label: L10n.Approval.reason, value: reason))
            }
        } else if module.contains("attendance_request") {
            // Server mengirim check_in/check_out - clock_in/clock_out adalah nama
            // lama yang tidak pernah ada di payload, jadi membacanya membuat baris
            // ini selalu tampil "- - -". Fallback-nya dipertahankan untuk payload
            // lama, dan jamnya diformat seperti cabang visit_attendance di atas.
            rows.append(InfoRowData(
                icon: "clock",
                label: L10n.Approval.checkInOut,
                value: "\(DateFormatters.timeOnly(data.checkIn ?? data.clockIn)) - \(DateFormatters.timeOnly(data.checkOut ?? data.clockOut))"
            ))
            if let reason = data.reason {
                rows.append(InfoRowData(icon: "note.text", label: L10n.Approval.reason, value: reason))
            }
        } else if module.contains("claim") {
            if data.claimNumber != nil || data.number != nil {
                rows.append(InfoRowData(
                    icon: "tag",
                    label: L10n.Approval.number,
                    value: data.claimNumber ?? data.number ?? ""
                ))
            }
            if data.nominal != nil || data.amount != nil {
                rows.append(InfoRowData(
                    icon: "banknote",
                    label: L10n.Approval.nominal,
                    value: formatCurrency(data.nominal ?? data.amount)
                ))
            }
        } else if module.contains("leave_request") {
            if data.leaveTypeName != nil || data.leaveType != nil {
                rows.append(InfoRowData(
                    icon: "square.grid.2x2",
                    label: L10n.Approval.leaveType,
                    value: data.leaveTypeName ?? data.leaveType ?? ""
                ))
            }
            rows.append(InfoRowData(
                icon: "calendar",
                label: L10n.Approval.period,
                value: "\(data.startDate ?? "-") - \(data.endDate ?? "-")"
            ))
            if let totalDays = data.totalDays {
                rows.append(InfoRowData(
                    icon: "hourglass",
                    label: L10n.Approval.totalDays,
                    value: L10n.Approval.daysCount(totalDays)
                ))
            }
            if let reason = data.reason {
                rows.append(InfoRowData(icon: "note.text", label: L10n.Approval.reason, value: reason))
            }
        }

        return rows
    }

    private func formatCurrency(_ value: String?) -> String {
        guard let value else { return "-" }
        return CurrencyFormatter.formatRupiah(Double(value) ?? 0)
    }

    private var typeIcon: String {
        let module = item.module?.lowercased() ?? ""
        if module.contains("leave") { return "airplane.departure" }
        if module.contains("visit_attendance") { return "mappin.and.ellipse" }
        if module.contains("attendance") { return "checklist" }
        if module.contains("claim") {
            // `receipt` baru ada sejak iOS 18.2; di bawahnya ikonnya kosong.
            if #available(iOS 18.2, *) { return "receipt" }
            return "list.bullet.rectangle.portrait"
        }
        return "doc.text"
    }

    private var typeColor: Color {
        let module = item.module?.lowercased() ?? ""
        if module.contains("leave") { return AppColors.orange }
        if module.contains("visit_attendance") { return AppColors.quickVisit }
        if module.contains("attendance") { return Color(hex: 0x5E8BFF) }
        if module.contains("claim") { return AppColors.red }
        return AppColors.grey
    }
}
