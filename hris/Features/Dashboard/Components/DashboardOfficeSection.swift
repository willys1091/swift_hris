import SwiftUI

struct DashboardOfficeSection: View {
    let leaves: [DashboardLeave]
    let birthdays: [DashboardBirthday]
    let showsLeave: Bool

    @Environment(\.colorScheme) private var colorScheme
    @State private var activeSheet: OfficeSheet?

    private enum OfficeSheet: String, Identifiable {
        case leave
        case birthday

        var id: String { rawValue }
    }

    private static let leaveRowLimit = 3
    private static let leaveInk = Color(light: 0xB4521A, dark: 0xFFB27A)
    private static let birthdayInk = Color(light: 0xB8306F, dark: 0xFF8CC0)
    private static let birthdayWash = LinearGradient(
        colors: [Color(light: 0xFDEAF3, dark: 0x3A1E3A), Color(light: 0xEEE9FF, dark: 0x2A2350)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    var body: some View {
        let now = Date()
        let leavePeople = OfficePeople.leaves(leaves, now: now)
        let birthdayGroups = OfficePeople.birthdays(birthdays, now: now)
        HStack(alignment: .top, spacing: 12) {
            if showsLeave {
                leaveWidget(leavePeople)
            }
            birthdayWidget(birthdayGroups)
        }
        .fixedSize(horizontal: false, vertical: true)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .leave:
                DashboardOfficeSheet(
                    title: L10n.Dashboard.onLeaveTodayTitle,
                    color: AppColors.quickLeave,
                    groups: [OfficeGroup(id: "leave", header: nil, people: leavePeople)]
                )
            case .birthday:
                DashboardOfficeSheet(
                    title: L10n.Dashboard.birthdaysThisMonth,
                    color: AppColors.birthday,
                    groups: birthdayGroups.sheetGroups
                )
            }
        }
    }

    private func widgetHeader(icon: String, title: String, tint: Color, showsChevron: Bool = true) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .appFont(13, weight: .bold)
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 9))
            Text(title)
                .appFont(12, weight: .semibold)
                .foregroundStyle(AppColors.textBody)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Spacer(minLength: 0)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .appFont(11, weight: .bold)
                    .foregroundStyle(AppColors.grey)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func leaveWidget(_ people: [OfficePerson]) -> some View {
        Button {
            if !people.isEmpty { activeSheet = .leave }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                widgetHeader(icon: "airplane.departure", title: L10n.Dashboard.onLeaveTodayTitle, tint: AppColors.quickLeave, showsChevron: !people.isEmpty)
                if people.isEmpty {
                    Spacer(minLength: 16)
                    Image(systemName: "checkmark.seal.fill")
                        .appFont(26)
                        .foregroundStyle(AppStatus.approved)
                    Text(L10n.Dashboard.noOneOnLeave)
                        .appFont(14, weight: .bold)
                        .foregroundStyle(AppColors.textTitle)
                        .padding(.top, 8)
                    Text(L10n.Dashboard.noOneOnLeaveHint)
                        .appFont(11)
                        .foregroundStyle(AppColors.textBody)
                        .lineLimit(3)
                        .padding(.top, 2)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(people.count)")
                            .appFont(34, weight: .heavy)
                            .monospacedDigit()
                            .foregroundStyle(AppColors.textTitle)
                        Text(L10n.Dashboard.peopleUnit)
                            .appFont(12, weight: .medium)
                            .foregroundStyle(AppColors.textBody)
                    }
                    .padding(.top, 10)
                    VStack(alignment: .leading, spacing: 9) {
                        ForEach(people.prefix(Self.leaveRowLimit)) { person in
                            HStack(spacing: 8) {
                                InitialsAvatar(name: person.name, photo: person.photo, size: 26)
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(Self.firstName(person.name))
                                        .appFont(12, weight: .semibold)
                                        .foregroundStyle(AppColors.textTitle)
                                        .lineLimit(1)
                                    Text(person.caption)
                                        .appFont(10, weight: .medium)
                                        .foregroundStyle(Self.leaveInk)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .padding(.top, 12)
                    Spacer(minLength: 10)
                    if people.count > Self.leaveRowLimit {
                        Text(L10n.Dashboard.othersCount(people.count - Self.leaveRowLimit))
                            .appFont(11, weight: .semibold)
                            .foregroundStyle(AppColors.primaryText)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .hrisCard(cornerRadius: 20)
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.pressable(scale: 0.98))
        .disabled(people.isEmpty)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(people.isEmpty ? L10n.Dashboard.noOneOnLeave : L10n.Dashboard.onLeaveCount(people.count))
        .accessibilityHint(people.isEmpty ? "" : L10n.Common.seeAll)
        .accessibilityAddTraits(people.isEmpty ? [] : .isButton)
    }

    @ViewBuilder
    private func birthdayWidget(_ groups: OfficeBirthdayGroups) -> some View {
        let featured = groups.today.first ?? groups.upcoming.first
        Button {
            if !groups.isEmpty { activeSheet = .birthday }
        } label: {
            Group {
                if let featured {
                    featuredBirthday(featured, isToday: !groups.today.isEmpty, groups: groups)
                        .background(Self.birthdayWash, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(alignment: .topTrailing) { sparkles }
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(AppColors.birthday.opacity(colorScheme == .dark ? 0.25 : 0.18), lineWidth: 1)
                        )
                } else {
                    quietBirthday(groups)
                        .hrisCard(cornerRadius: 20)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.pressable(scale: 0.98))
        .disabled(groups.isEmpty)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(featured?.accessibilityLabel ?? (groups.isEmpty ? L10n.Dashboard.noBirthdays : L10n.Dashboard.birthdaysAllPassed))
        .accessibilityHint(groups.isEmpty ? "" : L10n.Common.seeAll)
        .accessibilityAddTraits(groups.isEmpty ? [] : .isButton)
    }

    private func featuredBirthday(_ person: OfficePerson, isToday: Bool, groups: OfficeBirthdayGroups) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            widgetHeader(
                icon: "birthday.cake.fill",
                title: isToday ? L10n.Dashboard.birthdayTodayTitle : L10n.Dashboard.nextBirthdayTitle,
                tint: AppColors.birthday
            )
            InitialsAvatar(name: person.name, photo: person.photo, size: 50, ring: AppColors.birthday)
                .padding(.top, 14)
            Text(person.name)
                .appFont(15, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .padding(.top, 10)
            Text(isToday ? L10n.Dashboard.birthdayTodayCheer : person.when)
                .appFont(12, weight: .semibold)
                .foregroundStyle(Self.birthdayInk)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.top, 2)
            Spacer(minLength: 12)
            if let footer = birthdayFooter(groups, isToday: isToday) {
                Text(footer)
                    .appFont(10, weight: .medium)
                    .foregroundStyle(AppColors.textBody)
                    .lineLimit(2)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func birthdayFooter(_ groups: OfficeBirthdayGroups, isToday: Bool) -> String? {
        if isToday && groups.today.count > 1 {
            return L10n.Dashboard.moreBirthdaysToday(groups.today.count - 1)
        }
        let next = isToday ? groups.upcoming.first : groups.upcoming.dropFirst().first
        if let next {
            return L10n.Dashboard.nextBirthdayLine(Self.firstName(next.name), next.caption)
        }
        return nil
    }

    private var sparkles: some View {
        ZStack(alignment: .topTrailing) {
            Circle().fill(AppColors.birthday.opacity(0.08)).frame(width: 110, height: 110).offset(x: 44, y: -40)
            Circle().stroke(AppColors.birthday.opacity(0.14), lineWidth: 1).frame(width: 150, height: 150).offset(x: 62, y: -60)
            Image(systemName: "sparkles")
                .appFont(16, weight: .semibold)
                .foregroundStyle(AppColors.birthday.opacity(0.55))
                .offset(x: -16, y: 52)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func quietBirthday(_ groups: OfficeBirthdayGroups) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            widgetHeader(icon: "birthday.cake.fill", title: L10n.Dashboard.birthdaysThisMonth, tint: AppColors.birthday, showsChevron: !groups.isEmpty)
            Spacer(minLength: 16)
            Image(systemName: "gift.fill")
                .appFont(26)
                .foregroundStyle(AppColors.birthday.opacity(0.7))
            Text(groups.isEmpty ? L10n.Dashboard.noBirthdays : L10n.Dashboard.birthdaysAllPassed)
                .appFont(14, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 8)
            Text(groups.isEmpty ? L10n.Dashboard.noBirthdaysHint : L10n.Dashboard.birthdaysThisMonthCount(groups.past.count))
                .appFont(11)
                .foregroundStyle(AppColors.textBody)
                .lineLimit(3)
                .padding(.top, 2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private static func firstName(_ name: String) -> String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}

private struct DashboardOfficeSheet: View {
    let title: String
    let color: Color
    let groups: [OfficeGroup]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(title)
                    .appFont(17, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .accessibilityAddTraits(.isHeader)
                ForEach(groups) { group in
                    groupView(group)
                }
            }
            .padding(EdgeInsets(top: 24, leading: 16, bottom: 24, trailing: 16))
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(AppColors.background)
        .presentationBackground(AppColors.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func groupView(_ group: OfficeGroup) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let header = group.header {
                Text(header)
                    .appFont(11, weight: .semibold)
                    .foregroundStyle(AppColors.textBody)
                    .textCase(.uppercase)
                    .padding(.leading, 4)
                    .accessibilityAddTraits(.isHeader)
            }
            LazyVStack(spacing: 0) {
                ForEach(Array(group.people.enumerated()), id: \.element.id) { index, person in
                    if index > 0 {
                        Rectangle()
                            .fill(AppColors.border)
                            .frame(height: 1)
                            .padding(.leading, 66)
                    }
                    row(person)
                }
            }
            .hrisCard()
        }
    }

    private func row(_ person: OfficePerson) -> some View {
        HStack(spacing: 12) {
            InitialsAvatar(name: person.name, photo: person.photo, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(person.name)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(2)
                if let detail = person.detail {
                    Text(detail)
                        .appFont(12)
                        .foregroundStyle(AppColors.textBody)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing(person)
                .fixedSize()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .opacity(person.dimmed ? 0.45 : 1)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func trailing(_ person: OfficePerson) -> some View {
        if person.highlighted {
            Text(L10n.Dashboard.birthdayTodayBadge)
                .appFont(11, weight: .bold)
                .foregroundStyle(color)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(color.opacity(0.12), in: Capsule())
        } else if !person.trailing.isEmpty {
            Text(person.trailing)
                .appFont(12, weight: .medium)
                .foregroundStyle(AppColors.textBody)
                .lineLimit(1)
        }
    }
}

private struct OfficePerson: Identifiable {
    let id: String
    let name: String
    let photo: String?
    let detail: String?
    let caption: String
    let trailing: String
    let highlighted: Bool
    let dimmed: Bool
    let accessibilityLabel: String
    var badge: String? = nil
    var when: String = ""
}

private struct OfficeGroup: Identifiable {
    let id: String
    let header: String?
    let people: [OfficePerson]
}

private struct OfficeBirthdayGroups {
    let today: [OfficePerson]
    let upcoming: [OfficePerson]
    let past: [OfficePerson]

    var all: [OfficePerson] { today + upcoming + past }

    var isEmpty: Bool { today.isEmpty && upcoming.isEmpty && past.isEmpty }

    var sheetGroups: [OfficeGroup] {
        [
            OfficeGroup(id: "today", header: L10n.Dashboard.birthdayTodayBadge, people: today),
            OfficeGroup(id: "upcoming", header: L10n.Dashboard.birthdayGroupUpcoming, people: upcoming),
            OfficeGroup(id: "past", header: L10n.Dashboard.birthdayGroupPassed, people: past)
        ].filter { !$0.people.isEmpty }
    }
}

private enum OfficePeople {
    private enum Timing: Int {
        case today
        case upcoming
        case past
    }

    static func birthdays(_ items: [DashboardBirthday], now: Date) -> OfficeBirthdayGroups {
        let todayParts = OfficeDate.calendar.dateComponents([.month, .day], from: now)
        let entries = items.enumerated().map { index, item in
            let name = text(item.name) ?? L10n.Dashboard.unknown
            let date = OfficeDate.birthday(item.birthDate, now: now)
            let parts = date.map { OfficeDate.calendar.dateComponents([.month, .day], from: $0) }
            let day = parts?.day ?? Int.max
            let timing: Timing
            if let parts, parts.month == todayParts.month, let today = todayParts.day {
                timing = day == today ? .today : (day > today ? .upcoming : .past)
            } else if let date, date < OfficeDate.calendar.startOfDay(for: now) {
                timing = .past
            } else {
                timing = .upcoming
            }
            let caption: String
            let label: String
            if timing == .today {
                caption = L10n.Dashboard.birthdayTodayBadge
                label = L10n.Dashboard.a11yBirthdayToday(name)
            } else if let date {
                caption = timing == .upcoming ? OfficeDate.relative(date, now: now) : OfficeDate.short(date)
                label = L10n.Dashboard.a11yBirthday(name, OfficeDate.long(date))
            } else {
                caption = ""
                label = name
            }
            let person = OfficePerson(
                id: "\(item.id ?? -1)-\(index)",
                name: name,
                photo: item.photo,
                detail: detail(item.designation, item.department),
                caption: caption,
                trailing: date.map { OfficeDate.weekday($0) } ?? "",
                highlighted: timing == .today,
                dimmed: timing == .past,
                accessibilityLabel: label,
                badge: date.map { OfficeDate.day($0) },
                when: date.map { OfficeDate.whenText($0, now: now) } ?? ""
            )
            return (timing: timing, day: day, index: index, person: person)
        }
        let sorted = entries.sorted {
            ($0.timing.rawValue, $0.day, $0.index) < ($1.timing.rawValue, $1.day, $1.index)
        }
        return OfficeBirthdayGroups(
            today: sorted.filter { $0.timing == .today }.map(\.person),
            upcoming: sorted.filter { $0.timing == .upcoming }.map(\.person),
            past: sorted.filter { $0.timing == .past }.map(\.person)
        )
    }

    static func leaves(_ items: [DashboardLeave], now: Date) -> [OfficePerson] {
        let entries = items.enumerated().map { index, item in
            let name = text(item.user?.name) ?? L10n.Dashboard.unknown
            let start = OfficeDate.parse(item.startDate)
            let end = OfficeDate.parse(item.endDate)
            let caption: String
            let label: String
            if let end, OfficeDate.calendar.isDate(end, inSameDayAs: now) {
                if let start, start < OfficeDate.calendar.startOfDay(for: now) {
                    caption = L10n.Dashboard.leaveUntil(L10n.Dashboard.birthdayTodayBadge.lowercased())
                    label = L10n.Dashboard.a11yOnLeaveUntil(name, L10n.Dashboard.birthdayTodayBadge.lowercased())
                } else {
                    caption = L10n.Dashboard.leaveTodayOnly
                    label = L10n.Dashboard.a11yOnLeaveTodayOnly(name)
                }
            } else if let end {
                caption = L10n.Dashboard.leaveUntil(OfficeDate.short(end))
                label = L10n.Dashboard.a11yOnLeaveUntil(name, OfficeDate.long(end))
            } else {
                caption = ""
                label = name
            }
            let person = OfficePerson(
                id: "\(item.id ?? -1)-\(index)",
                name: name,
                photo: item.user?.photo,
                detail: detail(item.user?.designation, item.user?.department),
                caption: caption,
                trailing: OfficeDate.range(start, end),
                highlighted: false,
                dimmed: false,
                accessibilityLabel: label
            )
            return (endKey: OfficeDate.key(item.endDate) ?? "9999-99-99", index: index, person: person)
        }
        return entries.sorted { lhs, rhs in
            if lhs.endKey != rhs.endKey { return lhs.endKey < rhs.endKey }
            let order = lhs.person.name.localizedStandardCompare(rhs.person.name)
            if order != .orderedSame { return order == .orderedAscending }
            return lhs.index < rhs.index
        }
        .map(\.person)
    }

    private static func text(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }

    private static func detail(_ designation: String?, _ department: String?) -> String? {
        guard let designation = text(designation) else { return nil }
        guard let department = text(department) else { return designation }
        return "\(designation) \u{00b7} \(department)"
    }
}

private enum OfficeDate {
    static let calendar: Calendar = {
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

    private static let dayFormatter = makeFormatter("d")
    private static let shortFormatter = makeFormatter("d MMM")
    private static let longFormatter = makeFormatter("d MMMM")
    private static let weekdayFormatter = makeFormatter("EEE, d MMM")

    private static func makeFormatter(_ pattern: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = pattern
        return formatter
    }

    static func key(_ value: String?) -> String? {
        guard let value, value.count >= 10 else { return nil }
        if isInstant(value), let instant = DateFormatters.parse(value) {
            return parser.string(from: instant)
        }
        return String(value.prefix(10))
    }

    private static func isInstant(_ value: String) -> Bool {
        let rest = value.dropFirst(10)
        guard rest.first == "T" else { return false }
        return rest.hasSuffix("Z") || rest.contains("+") || rest.contains("-")
    }

    static func parse(_ value: String?) -> Date? {
        guard let key = key(value) else { return nil }
        return parser.date(from: key)
    }

    static func birthday(_ value: String?, now: Date) -> Date? {
        guard let date = parse(value) else { return nil }
        let parts = calendar.dateComponents([.month, .day], from: date)
        let year = calendar.component(.year, from: now)
        guard let month = parts.month, let day = parts.day,
              let first = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
              let days = calendar.range(of: .day, in: .month, for: first) else { return nil }
        return calendar.date(from: DateComponents(year: year, month: month, day: min(day, days.count)))
    }

    static func short(_ date: Date) -> String { string(shortFormatter, date) }

    static func day(_ date: Date) -> String { string(dayFormatter, date) }

    static func whenText(_ date: Date, now: Date) -> String {
        let relative = relative(date, now: now)
        let shortText = short(date)
        return relative == shortText ? weekday(date) : "\(weekday(date)) \u{00b7} \(relative)"
    }

    static func relative(_ date: Date, now: Date) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
        switch days {
        case 1: return L10n.Dashboard.tomorrow
        case 2...6: return L10n.Dashboard.inDays(days)
        default: return short(date)
        }
    }

    static func long(_ date: Date) -> String { string(longFormatter, date) }

    static func weekday(_ date: Date) -> String { string(weekdayFormatter, date) }

    static func range(_ start: Date?, _ end: Date?) -> String {
        guard let start, let end else { return (start ?? end).map { short($0) } ?? "" }
        if calendar.isDate(start, inSameDayAs: end) { return short(start) }
        if calendar.isDate(start, equalTo: end, toGranularity: .month) {
            return "\(string(dayFormatter, start))\u{2013}\(short(end))"
        }
        return "\(short(start)) \u{2013} \(short(end))"
    }

    private static func string(_ formatter: DateFormatter, _ date: Date) -> String {
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.calendar = calendar
        return formatter.string(from: date)
    }
}
