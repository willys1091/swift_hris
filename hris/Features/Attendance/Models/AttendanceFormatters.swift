import Foundation

enum AttendanceFormatters {
    private static func make(_ pattern: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = pattern
        return formatter
    }

    /// Formatter dengan nama hari/bulan yang mengikuti bahasa aktif aplikasi.
    private static func localized(_ pattern: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = pattern
        return formatter
    }

    static var fullDate: DateFormatter { localized("EEEE, dd MMM yyyy") }
    static let clock = make("HH:mm:ss")
    static let hourMinute = make("HH:mm")
    static let dayNumber = make("d")
    static var monthShort: DateFormatter { localized("MMM") }
    static var time: DateFormatter { localized("h:mm a") }
    static var simpleDate: DateFormatter { localized("dd MMM yyyy") }
    static var longDate: DateFormatter { localized("EEEE, dd MMMM yyyy") }
    static var monthTitle: DateFormatter { localized("MMMM yyyy") }
    static let apiDate = make("yyyy-MM-dd")

    static var gregorian: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    static func isSameDay(_ a: Foundation.Date?, _ b: Foundation.Date) -> Bool {
        guard let a else { return false }
        return Calendar.current.isDate(a, inSameDayAs: b)
    }
}
