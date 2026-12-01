import Foundation

struct AttendanceRequestModel: Decodable, Identifiable, Hashable {
    let id: Int
    let date: String?
    let day: String?
    let shiftId: Int?
    let isCheckIn: Bool?
    let checkIn: String?
    let attachmentIn: String?
    let isCheckOut: Bool?
    let checkOut: String?
    let attachmentOut: String?
    let reason: String?
    let status: String?
    let stateId: Int?
    let createdAt: String?
    let updatedAt: String?
    let approvals: [AttendanceRequestApproval]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        date = container.flexString("date")
        day = container.flexString("day")
        shiftId = container.flexInt("shift_id")
        isCheckIn = container.flexBool("is_check_in")
        checkIn = container.flexString("check_in")
        attachmentIn = container.flexString("attachment_in")
        isCheckOut = container.flexBool("is_check_out")
        checkOut = container.flexString("check_out")
        attachmentOut = container.flexString("attachment_out")
        reason = container.flexString("reason")
        status = container.flexString("status")
        stateId = container.flexInt("state_id")
        createdAt = container.flexString("created_at")
        updatedAt = container.flexString("updated_at")
        approvals = container.flexDecode([AttendanceRequestApproval].self, "approvals")
    }

    init(
        id: Int,
        date: String? = nil,
        day: String? = nil,
        shiftId: Int? = nil,
        isCheckIn: Bool? = nil,
        checkIn: String? = nil,
        attachmentIn: String? = nil,
        isCheckOut: Bool? = nil,
        checkOut: String? = nil,
        attachmentOut: String? = nil,
        reason: String? = nil,
        status: String? = nil,
        stateId: Int? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil,
        approvals: [AttendanceRequestApproval]? = nil
    ) {
        self.id = id
        self.date = date
        self.day = day
        self.shiftId = shiftId
        self.isCheckIn = isCheckIn
        self.checkIn = checkIn
        self.attachmentIn = attachmentIn
        self.isCheckOut = isCheckOut
        self.checkOut = checkOut
        self.attachmentOut = attachmentOut
        self.reason = reason
        self.status = status
        self.stateId = stateId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.approvals = approvals
    }
}

extension AttendanceRequestModel {
    private static let serverTimeZone = TimeZone(identifier: "Asia/Jakarta") ?? .current

    var requestDay: Foundation.Date? {
        if let day, let parsed = AttendanceFormatters.apiDate.date(from: day) {
            return parsed
        }
        guard let date, let instant = DateFormatters.parse(date) else { return nil }
        guard date.hasSuffix("Z") else { return instant }

        var serverCalendar = Calendar(identifier: .gregorian)
        serverCalendar.timeZone = Self.serverTimeZone
        let parts = serverCalendar.dateComponents([.year, .month, .day], from: instant)
        return AttendanceFormatters.gregorian.date(from: parts)
    }
}
