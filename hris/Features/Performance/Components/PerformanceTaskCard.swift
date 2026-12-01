import SwiftUI

struct PerformanceTaskCard: View {
    let task: PerformanceTask
    var onOpen: (() -> Void)?

    var body: some View {
        CustomCard {
            VStack(alignment: .leading, spacing: 12) {
                header
                PerformanceRoleChip(role: task.role, fallback: task.roleLabel)
                progressRow
                if onOpen != nil {
                    ctaRow
                }
            }
            .padding(16)
        }
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .onTapGesture {
            onOpen?()
        }
    }

    private var displayName: String {
        task.role == "self" ? L10n.Performance.you : (task.reviewee?.name ?? "-")
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            PerformanceAvatar(name: task.reviewee?.name ?? "", photo: task.reviewee?.photo, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(displayName)
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(2)
                let subtitle = PerformanceStyle.subtitle(task.reviewee?.designation, task.reviewee?.department)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .appFont(12)
                        .foregroundStyle(AppColors.textBody)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            PerformanceStatusBadge(status: task.status, fallback: task.statusLabel, compact: true)
        }
    }

    private var progressRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let progress = task.progress, progress.total > 0 {
                HStack(spacing: 4) {
                    InfoHint(message: L10n.Performance.Tip.eProgress) {
                        Text(L10n.Performance.progressCount(progress.answered, progress.total))
                            .appFont(11)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.textBody)
                    }
                    Spacer(minLength: 8)
                    deadlineText
                }
                ProgressView(value: progress.fraction)
                    .tint(task.isSubmitted ? AppStatus.approved : AppColors.primary)
            } else {
                HStack {
                    Spacer()
                    deadlineText
                }
            }
        }
    }

    @ViewBuilder
    private var deadlineText: some View {
        if task.isSubmitted, let submittedAt = task.submittedAt {
            Text(L10n.Performance.submittedOn(DateFormatters.simple(submittedAt)))
                .appFont(11)
                .foregroundStyle(AppColors.grey)
        } else if let due = PerformanceStyle.dueText(task.cycle?.reviewEnd) {
            let isNear = task.canEdit && PerformanceStyle.isDeadlineNear(task.cycle?.reviewEnd)
            Label(due, systemImage: "calendar")
                .appFont(11, weight: isNear ? .semibold : .regular)
                .foregroundStyle(isNear ? AppColors.orange : AppColors.grey)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
    }

    private var ctaLabel: String {
        if task.isSubmitted || !task.canEdit { return L10n.Performance.Guide.pCtaView }
        return task.status == "draft" ? L10n.Performance.Guide.pCtaCont : L10n.Performance.Guide.pCtaStart
    }

    private var ctaRow: some View {
        let isPrimary = task.canEdit && !task.isSubmitted
        return HStack {
            Spacer(minLength: 0)
            Button {
                onOpen?()
            } label: {
                HStack(spacing: 4) {
                    Text(ctaLabel)
                    Image(systemName: "chevron.right")
                        .appFont(10, weight: .bold)
                }
                .appFont(12, weight: .bold)
                .foregroundStyle(isPrimary ? AppColors.white : AppColors.primaryText)
                .padding(.horizontal, 14)
                .frame(minHeight: 32)
                .background(isPrimary ? AppColors.primaryText : AppColors.primary.opacity(0.1), in: Capsule())
            }
            .buttonStyle(.pressable)
        }
    }
}

struct PerformanceRoleChip: View {
    let role: String
    let fallback: String?

    var body: some View {
        HStack(spacing: 2) {
            Label {
                Text(L10n.Performance.role(role, fallback: fallback))
                    .lineLimit(1)
            } icon: {
                Image(systemName: "person.2.fill")
            }
            .appFont(11, weight: .semibold)
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(AppColors.primary.opacity(0.1), in: Capsule())
            if let tip = Self.tip(role) {
                InfoHint(title: L10n.Performance.role(role, fallback: fallback), message: tip)
            }
        }
    }

    static func tip(_ role: String) -> String? {
        switch role {
        case "self": L10n.Performance.Tip.eRoleSelf
        case "superior": L10n.Performance.Tip.eRoleSup
        case "peer": L10n.Performance.Tip.eRolePeer
        case "subordinate": L10n.Performance.Tip.eRoleSub
        default: nil
        }
    }
}

struct PerformanceStatusBadge: View {
    let status: String
    let fallback: String?
    var compact = false

    var body: some View {
        let color = PerformanceStyle.statusColor(status)
        let label = L10n.Performance.taskStatus(status, fallback: fallback)
        HStack(spacing: 0) {
            HStack(spacing: 4) {
                if !compact {
                    Image(systemName: PerformanceStyle.statusIcon(status))
                }
                Text(label)
                    .lineLimit(1)
            }
            .appFont(compact ? 11 : 12, weight: .bold)
            .foregroundStyle(color)
            .padding(.horizontal, compact ? 10 : 12)
            .padding(.vertical, compact ? 5 : 6)
            .background(color.opacity(0.15), in: Capsule())
            if let tip = Self.tip(status) {
                InfoHint(title: label, message: tip)
            }
        }
    }

    static func tip(_ status: String) -> String? {
        switch status {
        case "pending": L10n.Performance.Tip.eStPending
        case "draft": L10n.Performance.Tip.eStDraft
        case "submitted": L10n.Performance.Tip.eStSent
        default: nil
        }
    }
}
