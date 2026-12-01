import SwiftUI

struct StatusPill: View {
    let status: String?
    var label: String? = nil

    var body: some View {
        let style = Self.style(status)
        Text(label ?? style.label)
            .appFont(11, weight: .bold)
            .foregroundStyle(style.foreground)
            .lineLimit(1)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(style.background, in: Capsule())
    }

    static func style(_ status: String?) -> (label: String, foreground: Color, background: Color) {
        switch status?.lowercased() {
        case "active", "pending":
            (L10n.Core.statusPending, Color(light: 0x9A5B00, dark: 0xFFC56B), Color(light: 0xFFF1D9, dark: 0x3A2C10))
        case "approved", "approve":
            (L10n.Core.statusApproved, Color(light: 0x1E7A4C, dark: 0x6FD39E), Color(light: 0xE3F4EA, dark: 0x173527))
        case "rejected", "reject":
            (L10n.Core.statusRejected, Color(light: 0xC62828, dark: 0xFF8A80), Color(light: 0xFDE7E7, dark: 0x3D1A1A))
        case "on progress", "in progress", "progress", "processed":
            (L10n.Core.statusOnProgress, Color(light: 0x2F6FD6, dark: 0x8AB4FF), Color(light: 0xE8F1FE, dark: 0x1A2A45))
        case "cancelled", "canceled", "cancel":
            (L10n.Core.statusCancelled, Color(light: 0x6B6B8A, dark: 0xB4B4BE), Color(light: 0xEEEDF3, dark: 0x2A2A40))
        default:
            ((status ?? "-").capitalize(), Color(light: 0x6B6B8A, dark: 0xB4B4BE), Color(light: 0xEEEDF3, dark: 0x2A2A40))
        }
    }
}

struct DateBlock: View {
    let date: Foundation.Date?

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 1) {
            Text(date.map { Self.day.string(from: $0) } ?? "--")
                .appFont(17, weight: .heavy)
                .monospacedDigit()
            Text(date.map { Self.month.string(from: $0).uppercased() } ?? "")
                .appFont(9, weight: .bold)
                .tracking(0.5)
        }
        .foregroundStyle(AppColors.primaryText)
        .frame(width: 46, height: 50)
        .background(AppColors.primary.opacity(colorScheme == .dark ? 0.22 : 0.1), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityHidden(true)
    }

    private static var day: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "dd"
        return formatter
    }

    private static var month: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "MMM"
        return formatter
    }
}

struct MonthGroup<Item: Identifiable>: Identifiable {
    let id: String
    let title: String
    let items: [Item]
}

enum MonthGrouping {
    static func group<Item: Identifiable>(_ items: [Item], date: (Item) -> Foundation.Date?) -> [MonthGroup<Item>] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "LLLL yyyy"
        let keyFormatter = DateFormatter()
        keyFormatter.locale = Locale(identifier: "en_US_POSIX")
        keyFormatter.dateFormat = "yyyy-MM"

        var groups: [(key: String, title: String, items: [Item])] = []
        for item in items {
            let day = date(item)
            let key = day.map { keyFormatter.string(from: $0) } ?? "-"
            if let last = groups.last, last.key == key {
                groups[groups.count - 1].items.append(item)
            } else {
                groups.append((key, day.map { formatter.string(from: $0) } ?? "-", [item]))
            }
        }
        var seen: [String: Int] = [:]
        return groups.map { group in
            let count = seen[group.key, default: 0]
            seen[group.key] = count + 1
            return MonthGroup(id: "\(group.key)#\(count)", title: group.title, items: group.items)
        }
    }
}

struct MonthHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .appFont(11, weight: .bold)
            .tracking(0.6)
            .textCase(.uppercase)
            .foregroundStyle(AppColors.textBody)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .accessibilityAddTraits(.isHeader)
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .appFont(13, weight: isSelected ? .bold : .medium)
                .foregroundStyle(isSelected ? AppColors.white : AppColors.textBody)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? AppColors.primary : AppColors.surface, in: Capsule())
                .overlay(Capsule().stroke(isSelected ? Color.clear : AppColors.border, lineWidth: 1))
        }
        .buttonStyle(.pressable)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct AddFloatingButton<Destination: View>: View {
    let label: String
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            Image(systemName: "plus")
                .appFont(22, weight: .semibold)
                .foregroundStyle(AppColors.white)
                .frame(width: 56, height: 56)
                .background(
                    LinearGradient(
                        colors: [AppColors.primaryLight, AppColors.primary, AppColors.primaryDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: Circle()
                )
                .shadow(color: AppColors.primaryDark.opacity(0.45), radius: 12, x: 0, y: 6)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(label)
        .padding(20)
    }
}
