import SwiftUI

struct ApprovalTimeline: View {
    struct Entry {
        let userName: String?
        let status: String?
        let remarks: String?
        let approvalDate: String?

        init(
            userName: String? = nil,
            status: String? = nil,
            remarks: String? = nil,
            approvalDate: String? = nil
        ) {
            self.userName = userName
            self.status = status
            self.remarks = remarks
            self.approvalDate = approvalDate
        }
    }

    let approvals: [Entry]
    var title = L10n.Core.approvalHistory

    var body: some View {
        if !approvals.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .appFont(16, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                VStack(spacing: 0) {
                    ForEach(approvals.indices, id: \.self) { index in
                        row(approvals[index], isLast: index == approvals.count - 1)
                    }
                }
            }
        }
    }

    private func row(_ entry: Entry, isLast: Bool) -> some View {
        let cfg = AppStatus.config(entry.status ?? "Pending")
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: cfg.icon)
                .appFont(24)
                .foregroundStyle(StatusPill.style(entry.status ?? "pending").foreground)
                .frame(width: 40, height: 28)
            card(entry, cfg: cfg)
                .padding(.bottom, 16)
        }
        .background(alignment: .topLeading) {
            if !isLast {
                Rectangle()
                    .fill(AppColors.separator)
                    .frame(width: 2)
                    .frame(width: 40)
                    .padding(.top, 32)
            }
        }
    }

    private func card(_ entry: Entry, cfg: (bg: Color, color: Color, icon: String, label: String)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.userName ?? L10n.Core.unknownUser)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                Spacer()
                StatusPill(status: entry.status ?? "pending", label: cfg.label)
            }
            if let remarks = entry.remarks, !remarks.isEmpty {
                Text("\"\(remarks)\"")
                    .appFont(12)
                    .italic()
                    .foregroundStyle(AppColors.textBody)
            }
            Text(entry.approvalDate != nil ? DateFormatters.withTime(entry.approvalDate) : L10n.Core.waitingForApproval)
                .appFont(11)
                .foregroundStyle(AppColors.grey)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hrisCard(cornerRadius: 12)
    }
}
