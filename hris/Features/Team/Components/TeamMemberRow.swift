import SwiftUI

struct TeamMemberRow: View {
    let member: TeamMember
    let today: String
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let stacked = dynamicTypeSize.isAccessibilitySize
        return Button(action: action) {
            HStack(spacing: 12) {
                TeamStatusAvatar(member: member, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(member.name)
                            .appFont(15, weight: .semibold)
                            .foregroundStyle(AppColors.textTitle)
                            .lineLimit(stacked ? 2 : 1)
                        if member.isBirthdayToday {
                            Text(verbatim: "\u{1F382}")
                                .appFont(14)
                                .fixedSize()
                        }
                    }
                    if let subtitle = member.subtitle {
                        Text(subtitle)
                            .appFont(12)
                            .foregroundStyle(AppColors.textBody)
                            .lineLimit(stacked ? 2 : 1)
                    }
                    if stacked {
                        TeamLeavePill(member: member, today: today)
                            .fixedSize()
                            .padding(.top, 4)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !stacked {
                    TeamLeavePill(member: member, today: today)
                        .fixedSize()
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable(scale: 0.98))
        .accessibilityLabel(member.accessibilityLabel(today: today))
    }
}

struct TeamLeavePill: View {
    let member: TeamMember
    let today: String

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let text = member.leavePill(today: today) {
            Text(text)
                .appFont(11, weight: .semibold)
                .foregroundStyle(TeamLeave.ink)
                .lineLimit(1)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(TeamLeave.color.opacity(colorScheme == .dark ? 0.2 : 0.12), in: Capsule())
        }
    }
}
