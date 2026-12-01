import Foundation

extension TeamMember {
    var subtitle: String? {
        let parts = [designation, department].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " \u{00b7} ")
    }

    func leaveEndsToday(_ today: String) -> Bool {
        TeamDate.key(leaveUntil) == today
    }

    func leavePill(today: String) -> String? {
        guard onLeave else { return nil }
        if leaveEndsToday(today) { return L10n.Team.onLeaveToday }
        guard let date = TeamDate.parse(leaveUntil) else { return L10n.Team.onLeave }
        return L10n.Team.pillLeaveUntil(TeamDate.short(date))
    }

    func leaveDetail(today: String) -> String? {
        guard onLeave else { return nil }
        if leaveEndsToday(today) { return L10n.Team.onLeaveToday }
        guard let date = TeamDate.parse(leaveUntil) else { return L10n.Team.onLeave }
        return L10n.Team.statusLeaveUntil(TeamDate.long(date))
    }

    var birthdayText: String? {
        guard let birthday else { return nil }
        let date = TeamDate.dayMonth(month: birthday.month, day: birthday.day)
        return isBirthdayToday ? "\(date) \u{00b7} \(L10n.Team.birthdayTodayValue)" : date
    }

    func accessibilityLabel(today: String) -> String {
        let parts = [name, designation, leaveDetail(today: today)].compactMap { $0 }
        return parts.joined(separator: ", ") + (isBirthdayToday ? L10n.Team.a11yBirthdayToday : "")
    }

    var callURL: URL? {
        if let whatsapp {
            let digits = Self.digits(whatsapp)
            if !digits.isEmpty { return URL(string: "tel:+" + digits) }
        }
        guard let phone else { return nil }
        let digits = Self.digits(phone)
        guard !digits.isEmpty else { return nil }
        return URL(string: "tel:" + (phone.hasPrefix("+") ? "+" : "") + digits)
    }

    var whatsappURL: URL? {
        guard let whatsapp else { return nil }
        let digits = Self.digits(whatsapp)
        guard !digits.isEmpty else { return nil }
        return URL(string: "https://wa.me/\(digits)")
    }

    var emailURL: URL? {
        guard let email, email.contains("@") else { return nil }
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = email
        return components.url
    }

    private static func digits(_ value: String) -> String {
        value.filter { $0.isASCII && $0.isNumber }
    }
}
