import Foundation

enum TeamDate {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .autoupdatingCurrent
        return calendar
    }()

    private static let parser: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = calendar
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static var formatters: [String: DateFormatter] = [:]

    static func key(_ value: String?) -> String? {
        guard let value, value.count >= 10 else { return nil }
        let key = String(value.prefix(10))
        return parser.date(from: key) == nil ? nil : key
    }

    static func todayKey() -> String {
        parser.string(from: Date())
    }

    static func parse(_ value: String?) -> Date? {
        key(value).flatMap { parser.date(from: $0) }
    }

    static func short(_ date: Date) -> String {
        formatter(template: "MMMd").string(from: date)
    }

    static func long(_ date: Date) -> String {
        formatter(pattern: "d MMMM yyyy").string(from: date)
    }

    static func dayMonth(month: Int, day: Int) -> String {
        guard let date = calendar.date(from: DateComponents(year: 2000, month: month, day: day)) else {
            return "\(day)/\(month)"
        }
        return formatter(pattern: "d MMMM").string(from: date)
    }

    private static func formatter(pattern: String) -> DateFormatter {
        cached("p|\(pattern)") { $0.dateFormat = pattern }
    }

    private static func formatter(template: String) -> DateFormatter {
        cached("t|\(template)") { $0.setLocalizedDateFormatFromTemplate(template) }
    }

    private static func cached(_ name: String, configure: (DateFormatter) -> Void) -> DateFormatter {
        let localeId = L10n.localeIdentifier
        let cacheKey = "\(localeId)|\(name)"
        if let formatter = formatters[cacheKey] { return formatter }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: localeId)
        formatter.calendar = calendar
        formatter.timeZone = .autoupdatingCurrent
        configure(formatter)
        formatters[cacheKey] = formatter
        return formatter
    }
}
