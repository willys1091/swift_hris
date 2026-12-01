import SwiftUI

struct LeaveRequestCard: View {
    let item: LeaveRequest

    var body: some View {
        HStack(spacing: 12) {
            DateBlock(date: item.firstDay)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.leaveTypeName ?? L10n.LeaveRequest.title)
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(1)
                Text(detailLine)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            StatusPill(status: item.status)
        }
        .padding(12)
        .hrisCard(cornerRadius: 14)
        .accessibilityElement(children: .combine)
    }

    private var detailLine: String {
        var parts = [whenText]
        if let days = item.dayCount {
            parts.append(L10n.LeaveRequest.daysCount(days))
        }
        if let substitute = item.substituteName, !substitute.isEmpty {
            parts.append("\(L10n.LeaveRequest.substitute) \(substitute)")
        }
        return parts.joined(separator: " \u{00b7} ")
    }

    private var whenText: String {
        guard let first = item.firstDay else { return "-" }
        let last = item.lastDay ?? first
        let calendar = AttendanceFormatters.gregorian
        if calendar.isDate(first, inSameDayAs: last) {
            return Self.format("EEEE", first)
        }
        if calendar.isDate(first, equalTo: last, toGranularity: .month) {
            return "\(Self.format("d", first))\u{2013}\(Self.format("d MMM", last))"
        }
        return "\(Self.format("d MMM", first)) \u{2013} \(Self.format("d MMM", last))"
    }

    private static func format(_ pattern: String, _ date: Foundation.Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}
