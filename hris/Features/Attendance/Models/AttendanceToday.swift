import Foundation

struct AttendanceToday {
    enum Stage: String {
        case notStarted = "not_started"
        case working
        case done
    }

    enum OffReason: String {
        case leave
        case scheduled
        case holiday
        case weekend
    }

    var dateKey: String
    var branchDate: String?
    var shiftName: String?
    var shiftStart: String?
    var shiftEnd: String?
    var offReason: OffReason?
    var checkInAt: Foundation.Date?
    var checkOutAt: Foundation.Date?
    var lateMinutes: Int
    var stage: Stage
    var timeZone: TimeZone

    var isDayOff: Bool { offReason != nil }

    init(_ response: AttendanceDayResponse, dateKey: String) {
        let timeZone = response.timeZone ?? .current
        let today = response.today
        let day = response.days.first { $0.date == dateKey }
        let shift = today?.stage == nil ? (day?.shift ?? today?.shift) : today?.shift

        self.dateKey = dateKey
        self.timeZone = timeZone
        branchDate = today?.date
        shiftName = shift?.name
        shiftStart = shift?.start
        shiftEnd = shift?.end
        offReason = today?.offReason ?? (today?.dayOff == true ? .scheduled : nil)

        if let stage = today?.stage {
            checkInAt = Self.parse(today?.checkin?.datetime, in: timeZone)
            checkOutAt = Self.parse(today?.checkout?.datetime, in: timeZone)
            lateMinutes = today?.checkin?.lateTime ?? 0
            self.stage = stage
        } else {
            let checkIn = Self.parse(day?.checkin?.datetime, in: timeZone)
            let checkOut = Self.parse(day?.checkout?.datetime, in: timeZone)
            checkInAt = checkIn
            lateMinutes = day?.checkin?.lateTime ?? 0
            if let checkIn {
                let closed = checkOut.map { $0 > checkIn } ?? false
                checkOutAt = closed ? checkOut : nil
                stage = closed ? .done : .working
            } else {
                checkOutAt = nil
                stage = .notStarted
            }
        }
    }

    private init(placeholderFor dateKey: String) {
        self.dateKey = dateKey
        branchDate = nil
        shiftName = "Morning"
        shiftStart = "08:00"
        shiftEnd = "17:00"
        offReason = nil
        checkInAt = nil
        checkOutAt = nil
        lateMinutes = 0
        stage = .notStarted
        timeZone = .current
    }

    static func placeholder(_ dateKey: String) -> AttendanceToday {
        AttendanceToday(placeholderFor: dateKey)
    }

    func clockText(_ date: Foundation.Date?) -> String {
        guard let date else { return "--:--" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    private static func parse(_ text: String?, in timeZone: TimeZone) -> Foundation.Date? {
        guard let text, !text.isEmpty else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.date(from: text) ?? DateFormatters.parse(text)
    }
}

struct AttendanceDayResponse: Decodable {
    let days: [AttendanceDayPayload]
    let today: AttendanceTodayMeta?
    let timeZone: TimeZone?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        days = container.flexDecode([AttendanceDayPayload].self, "data") ?? []
        let meta = container.flexDecode(AttendanceDayMeta.self, "meta")
        today = meta?.today
        timeZone = meta?.timezone.flatMap(TimeZone.init(identifier:))
    }
}

struct AttendanceDayMeta: Decodable {
    let today: AttendanceTodayMeta?
    let timezone: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        today = container.flexDecode(AttendanceTodayMeta.self, "today")
        timezone = container.flexString("timezone")
    }
}

struct AttendanceTodayMeta: Decodable {
    let date: String?
    let dayOff: Bool
    let offReason: AttendanceToday.OffReason?
    let shift: AttendanceShiftPayload?
    let stage: AttendanceToday.Stage?
    let checkin: AttendanceEventPayload?
    let checkout: AttendanceEventPayload?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        date = container.flexString("date")
        dayOff = container.flexBool("day_off") ?? false
        offReason = container.flexString("off_reason").flatMap(AttendanceToday.OffReason.init(rawValue:))
        shift = container.flexDecode(AttendanceShiftPayload.self, "shift")
        stage = container.flexString("stage").flatMap(AttendanceToday.Stage.init(rawValue:))
        checkin = container.flexDecode(AttendanceEventPayload.self, "checkin")
        checkout = container.flexDecode(AttendanceEventPayload.self, "checkout")
    }
}

struct AttendanceDayPayload: Decodable {
    let date: String?
    let shift: AttendanceShiftPayload?
    let checkin: AttendanceEventPayload?
    let checkout: AttendanceEventPayload?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        date = container.flexString("date")
        shift = container.flexDecode(AttendanceShiftPayload.self, "shift")
        checkin = container.flexDecode(AttendanceEventPayload.self, "checkin")
        checkout = container.flexDecode(AttendanceEventPayload.self, "checkout")
    }
}

struct AttendanceShiftPayload: Decodable {
    let name: String?
    let start: String?
    let end: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        name = container.flexString("name")
        start = container.flexString("start")
        end = container.flexString("end")
    }
}

struct AttendanceEventPayload: Decodable {
    let datetime: String?
    let lateTime: Int?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        datetime = container.flexString("datetime")
        lateTime = container.flexInt("late_time")
    }
}
