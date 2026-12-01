import SwiftUI

enum PerformanceStyle {
    static let draftColor = Color(hex: 0x5E8BFF)

    static func statusColor(_ status: String) -> Color {
        switch status {
        case "submitted": AppStatus.approved
        case "draft": draftColor
        default: AppStatus.pending
        }
    }

    static func statusIcon(_ status: String) -> String {
        switch status {
        case "submitted": "checkmark.circle.fill"
        case "draft": "pencil.circle.fill"
        default: "clock.fill"
        }
    }

    static func scaleColor(_ value: Int) -> Color {
        switch value {
        case 1: Color(hex: 0xC62828)
        case 2: Color(hex: 0xEF6C00)
        case 3: Color(hex: 0x00897B)
        case 4: Color(hex: 0x2E7D32)
        default: AppColors.primary
        }
    }

    static func classificationColor(_ value: Int?, hex: String?) -> Color {
        if let hex, hex.hasPrefix("#"), UInt32(String(hex.dropFirst().prefix(6)), radix: 16) != nil {
            return AppColors.fromString(hex)
        }
        switch value {
        case 1: return Color(hex: 0x1565C0)
        case 2: return Color(hex: 0x2E7D32)
        case 3: return Color(hex: 0x00897B)
        case 4: return Color(hex: 0xEF6C00)
        case 5: return Color(hex: 0xC62828)
        default: return AppColors.grey
        }
    }

    private static let scoreFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.roundingMode = .halfUp
        return formatter
    }()

    static func score(_ value: Double?, digits: Int = 2) -> String {
        guard let value else { return "-" }
        scoreFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        scoreFormatter.minimumFractionDigits = digits
        scoreFormatter.maximumFractionDigits = digits
        return scoreFormatter.string(from: NSNumber(value: value)) ?? String(format: "%.\(digits)f", value)
    }

    static func rawScore(_ value: Double?) -> String {
        guard let value else { return "-" }
        return score(value, digits: value.rounded() == value ? 0 : 2)
    }

    static func textLength(_ text: String) -> Int {
        text.unicodeScalars.count
    }

    static func truncated(_ text: String, limit: Int) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.prefix(limit)))
    }

    static func period(_ start: String?, _ end: String?) -> String {
        let hasStart = !(start ?? "").isEmpty
        let hasEnd = !(end ?? "").isEmpty
        switch (hasStart, hasEnd) {
        case (true, true): return "\(DateFormatters.simple(start)) - \(DateFormatters.simple(end))"
        case (true, false): return DateFormatters.simple(start)
        case (false, true): return DateFormatters.simple(end)
        default: return "-"
        }
    }

    static func kpiName(_ name: String, _ nameEn: String?) -> String {
        if LanguageManager.shared.language == .en, let nameEn, !nameEn.isEmpty {
            return nameEn
        }
        return name
    }

    static func isDeadlineNear(_ date: String?) -> Bool {
        guard let days = daysLeft(date) else { return false }
        return days <= 3
    }

    static func daysLeft(_ date: String?) -> Int? {
        guard let deadline = DateFormatters.parse(date) else { return nil }
        let calendar = Calendar.current
        return calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: Foundation.Date()),
            to: calendar.startOfDay(for: deadline)
        ).day
    }

    static func dueText(_ date: String?) -> String? {
        guard let date, !date.isEmpty else { return nil }
        let label = DateFormatters.simple(date)
        guard let days = daysLeft(date) else { return label }
        if days == 0 { return L10n.Performance.Guide.pDueToday(date: label) }
        if days > 0 { return L10n.Performance.Guide.pDue(date: label, count: days) }
        return label
    }

    static func clockTime(_ date: Foundation.Date) -> String {
        timeFormatter.string(from: date)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static func subtitle(_ parts: String?...) -> String {
        parts.compactMap { part in
            guard let part, !part.isEmpty else { return nil }
            return part
        }
        .joined(separator: " • ")
    }
}
