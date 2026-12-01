import SwiftUI

struct ApprovalDetailScreen: View {
    let item: Approval

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                headerCard
                Text(L10n.Approval.requestDetails)
                    .appFont(16, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .padding(.top, 24)
                detailsCard
                    .padding(.top, 10)
                AttachmentSection(items: attachmentItems)
            }
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Approval.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(item.formattedModule)
                    .appFont(12, weight: .semibold)
                    .foregroundStyle(AppColors.textBody)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppColors.background, in: RoundedRectangle(cornerRadius: 8))
                Spacer()
                StatusPill(status: item.status, label: L10n.Approval.statusLabel(item.status))
            }
            Text(item.requester ?? L10n.Approval.unknown)
                .appFont(22, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 16)
            Text(L10n.Approval.requester)
                .appFont(12)
                .foregroundStyle(AppColors.textBody)
                .padding(.top, 4)
            Rectangle()
                .fill(AppColors.grey.opacity(0.15))
                .frame(height: 1)
                .padding(.top, 20)
            labeledRow(
                icon: "calendar",
                label: L10n.Approval.submittedAt,
                value: DateFormatters.withTime(item.createdAt)
            )
            .padding(.top, 16)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard(cornerRadius: 20)
    }

    private func labeledRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .appFont(20)
                .foregroundStyle(AppColors.grey)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                Text(value)
                    .appFont(14, weight: .medium)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Baris detail per modul dari payload API — hanya field terisi yang tampil.
    private var detailFields: [(label: String, value: String)] {
        guard let d = item.detail else { return [] }
        var rows: [(String, String)] = []

        func add(_ label: String, _ value: String?) {
            guard let value, !value.isEmpty, value != "-" else { return }
            rows.append((label, value))
        }

        switch item.module {
        case "attendance_request":
            add(L10n.Approval.checkIn, DateFormatters.withTime(d.checkIn ?? d.clockIn))
            add(L10n.Approval.checkOut, DateFormatters.withTime(d.checkOut ?? d.clockOut))
            add(L10n.Approval.reason, d.reason)
        case "leave_request":
            add(L10n.Approval.leaveType, d.leaveTypeName ?? d.leaveType)
            if d.startDate != nil {
                add(L10n.Approval.period, "\(DateFormatters.simple(d.startDate)) - \(DateFormatters.simple(d.endDate))")
            }
            add(L10n.Approval.totalDays, d.totalDays.map { L10n.Approval.daysCount($0) })
            add(L10n.Approval.substitute, d.substitute)
            add(L10n.Approval.reason, d.reason)
        case "visit_attendance":
            add(L10n.Approval.site, d.site)
            add(L10n.Approval.checkIn, DateFormatters.withTime(d.checkIn))
            add(L10n.Approval.checkOut, DateFormatters.withTime(d.checkOut))
            add(L10n.Approval.reason, d.reason)
        case "claim":
            add(L10n.Approval.phoneNumber, d.phone)
            if d.periodMonth != nil {
                add(L10n.Approval.period, DateFormatters.period(d.periodMonth.flatMap(Int.init), d.periodYear.flatMap(Int.init)))
            }
            add(L10n.Approval.purchaseDate, DateFormatters.simple(d.purchaseDate))
            add(L10n.Approval.nominal, CurrencyFormatter.tryFormatRupiah(d.amount ?? d.nominal))
            add(L10n.Approval.remarks, d.remarks)
        case "loan_request":
            add(L10n.Approval.loanType, d.loanType)
            add(L10n.Approval.nominal, CurrencyFormatter.tryFormatRupiah(d.amountRequested))
            add(L10n.Approval.tenor, d.tenorMonth.map { L10n.Approval.monthCount($0) })
            add(L10n.Approval.purpose, d.purpose)
            add(L10n.Approval.requestDate, DateFormatters.simple(d.requestDate))
        default:
            add(L10n.Approval.reason, d.reason)
            add(L10n.Approval.remarks, d.remarks)
        }

        return rows
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            if detailFields.isEmpty {
                Text(L10n.Approval.noDetail)
                    .appFont(14)
                    .foregroundStyle(AppColors.textBody)
            } else {
                ForEach(Array(detailFields.enumerated()), id: \.offset) { index, field in
                    if index > 0 {
                        Rectangle()
                            .fill(AppColors.grey.opacity(0.12))
                            .frame(height: 1)
                            .padding(.vertical, 12)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(field.label)
                            .appFont(12)
                            .foregroundStyle(AppColors.textBody)
                        Text(field.value)
                            .appFont(14, weight: .medium)
                            .foregroundStyle(AppColors.textTitle)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard()
    }

    /// Lampiran dari payload API. Tidak ada cabang per modul: hanya modul yang
    /// punya lampiran yang mengirim key-nya, dan modul tanpa lampiran
    /// (loan_request) menghasilkan daftar kosong sehingga kartunya tidak tampil.
    private var attachmentItems: [AttachmentItem] {
        guard let d = item.detail else { return [] }
        return [
            AttachmentItem(label: L10n.Core.attachmentIn, path: d.attachmentIn),
            AttachmentItem(label: L10n.Core.attachmentOut, path: d.attachmentOut),
            AttachmentItem(label: L10n.Core.attachment, path: d.attachment)
        ].compactMap { $0 }
    }
}
