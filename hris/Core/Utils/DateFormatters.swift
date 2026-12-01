import Foundation

enum DateFormatters {
    private static let isoFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let iso: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static func makeFormatter(_ pattern: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = pattern
        return formatter
    }

    private static let localParsers: [DateFormatter] = [
        makeFormatter("yyyy-MM-dd'T'HH:mm:ss.SSSSSS"),
        makeFormatter("yyyy-MM-dd'T'HH:mm:ss.SSS"),
        makeFormatter("yyyy-MM-dd'T'HH:mm:ss"),
        makeFormatter("yyyy-MM-dd HH:mm:ss"),
        makeFormatter("yyyy-MM-dd HH:mm"),
        makeFormatter("yyyy-MM-dd")
    ]

    private static let fullFormatter = makeFormatter("EEEE, dd MMM yyyy")
    private static let simpleFormatter = makeFormatter("dd MMM yyyy")
    private static let withTimeFormatter = makeFormatter("dd MMM yyyy HH:mm")
    private static let timeOnlyFormatter = makeFormatter("HH:mm")
    private static let periodFormatter = makeFormatter("MMMM yyyy")

    static func parse(_ dateStr: String?) -> Foundation.Date? {
        guard let dateStr, !dateStr.isEmpty else { return nil }
        if let date = isoFractional.date(from: dateStr) { return date }
        if let date = iso.date(from: dateStr) { return date }
        for parser in localParsers {
            if let date = parser.date(from: dateStr) { return date }
        }
        return nil
    }

    static func full(_ dateStr: String?) -> String {
        guard let dateStr, !dateStr.isEmpty else { return "-" }
        guard let date = parse(dateStr) else { return dateStr }
        fullFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        return fullFormatter.string(from: date)
    }

    static func simple(_ dateStr: String?) -> String {
        guard let dateStr, !dateStr.isEmpty else { return "-" }
        guard let date = parse(dateStr) else { return dateStr }
        simpleFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        return simpleFormatter.string(from: date)
    }

    static func withTime(_ dateStr: String?) -> String {
        guard let dateStr, !dateStr.isEmpty else { return "-" }
        guard let date = parse(dateStr) else { return dateStr }
        withTimeFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        return withTimeFormatter.string(from: date)
    }

    static func timeOnly(_ dateStr: String?) -> String {
        guard let dateStr, !dateStr.isEmpty else { return "--:--" }
        guard let date = parse(dateStr) else { return dateStr }
        return timeOnlyFormatter.string(from: date)
    }

    static func submitted(_ dateStr: String?) -> String {
        guard let dateStr, !dateStr.isEmpty, parse(dateStr) != nil else { return "-" }
        return L10n.Core.submittedOn(withTime(dateStr))
    }

    static func period(_ month: Int?, _ year: Int?) -> String {
        guard let month, let year else { return "-" }
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        guard let date = Calendar.current.date(from: components) else { return "-" }
        periodFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        return periodFormatter.string(from: date)
    }
}
