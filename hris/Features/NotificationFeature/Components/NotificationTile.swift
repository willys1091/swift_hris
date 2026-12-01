import SwiftUI

struct NotificationTile: View {
    let item: NotificationItem
    var onTap: (() -> Void)? = nil

    @Environment(\.colorScheme) private var colorScheme

    private var isUnread: Bool {
        item.isRead == false
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: style.icon)
                .appFont(16, weight: .semibold)
                .foregroundStyle(style.color)
                .frame(width: 38, height: 38)
                .background(style.color.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(item.title ?? L10n.NotificationFeature.noTitle)
                        .appFont(14, weight: isUnread ? .bold : .semibold)
                        .foregroundStyle(AppColors.textTitle)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(item.timeText)
                        .appFont(11, weight: .medium)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.textBody)
                }
                if let message = item.message, !message.isEmpty {
                    Text(message)
                        .appFont(13)
                        .foregroundStyle(AppColors.textBody)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if isUnread {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 8, height: 8)
                    .padding(.top, 6)
                    .accessibilityLabel(L10n.NotificationFeature.unread)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(isUnread ? AppColors.primary.opacity(colorScheme == .dark ? 0.1 : 0.045) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture { onTap?() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var style: (icon: String, color: Color) {
        Self.style(for: item.type)
    }

    static func style(for type: String?) -> (icon: String, color: Color) {
        switch type?.lowercased() {
        case "attendance": ("checkmark.circle.fill", AppColors.quickAttendance)
        case "attendance-request": ("calendar.badge.clock", AppColors.quickRequest)
        case "leave-request": ("airplane.departure", AppColors.quickLeave)
        case "claim-mobile", "claim": ("iphone", AppColors.quickMobile)
        case "visit-attendance": ("mappin.and.ellipse", AppColors.quickVisit)
        case "approval", "request": ("checkmark.seal.fill", AppColors.primaryText)
        case "news": ("newspaper.fill", AppColors.categoryPolicy)
        case "performance-review", "performance-result": ("chart.line.uptrend.xyaxis", Color(hex: 0x8B5CF6))
        case "warning": ("exclamationmark.triangle.fill", AppColors.orange)
        default: ("bell.fill", AppColors.primaryText)
        }
    }
}
