import Foundation

struct LeaveRequest: Decodable, Identifiable, Hashable {
    let id: Int
    let leaveTypeId: Int?
    let leaveTypeName: String?
    let startDate: String?
    let endDate: String?
    let startDay: String?
    let endDay: String?
    let effectiveDays: [String]?
    let totalDays: Int?
    let totalEffectiveDays: Int?
    let reason: String?
    let attachment: String?
    let substituteId: Int?
    let substituteName: String?
    let status: String?
    let stateId: Int?
    let approvalId: Int?
    let approvals: [LeaveRequestApproval]?
    let createdAt: String?
    let updatedAt: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        leaveTypeId = container.flexInt("leave_type_id")
        leaveTypeName = container.flexString("leave_type_name")
        startDate = container.flexString("start_date")
        endDate = container.flexString("end_date")
        startDay = container.flexString("start_day")
        endDay = container.flexString("end_day")
        effectiveDays = container.flexDecode([String].self, "dates")
        totalDays = container.flexInt("total_days")
        totalEffectiveDays = container.flexInt("total_effective_days")
        reason = container.flexString("reason")
        attachment = container.flexString("attachment")
        substituteId = container.flexInt("substitute_id")
        substituteName = container.flexString("substitute_name")
        status = container.flexString("status")
        stateId = container.flexInt("state_id")
        approvalId = container.flexInt("approval_id")
        approvals = container.flexDecode([LeaveRequestApproval].self, "approvals")
        createdAt = container.flexString("created_at")
        updatedAt = container.flexString("updated_at")
    }

    init(
        id: Int,
        leaveTypeId: Int? = nil,
        leaveTypeName: String? = nil,
        startDate: String? = nil,
        endDate: String? = nil,
        startDay: String? = nil,
        endDay: String? = nil,
        effectiveDays: [String]? = nil,
        totalDays: Int? = nil,
        totalEffectiveDays: Int? = nil,
        reason: String? = nil,
        attachment: String? = nil,
        substituteId: Int? = nil,
        substituteName: String? = nil,
        status: String? = nil,
        stateId: Int? = nil,
        approvalId: Int? = nil,
        approvals: [LeaveRequestApproval]? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.leaveTypeId = leaveTypeId
        self.leaveTypeName = leaveTypeName
        self.startDate = startDate
        self.endDate = endDate
        self.startDay = startDay
        self.endDay = endDay
        self.effectiveDays = effectiveDays
        self.totalDays = totalDays
        self.totalEffectiveDays = totalEffectiveDays
        self.reason = reason
        self.attachment = attachment
        self.substituteId = substituteId
        self.substituteName = substituteName
        self.status = status
        self.stateId = stateId
        self.approvalId = approvalId
        self.approvals = approvals
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension LeaveRequest {
    private static let serverTimeZone = TimeZone(identifier: "Asia/Jakarta") ?? .current

    var firstDay: Foundation.Date? {
        Self.day(plain: startDay, fallback: startDate)
    }

    var lastDay: Foundation.Date? {
        Self.day(plain: endDay, fallback: endDate)
    }

    var dayCount: Int? {
        totalEffectiveDays ?? totalDays
    }

    var periodText: String {
        guard let first = firstDay else { return "-" }
        let last = lastDay ?? first
        if AttendanceFormatters.gregorian.isDate(first, inSameDayAs: last) {
            return AttendanceFormatters.fullDate.string(from: first)
        }
        return "\(AttendanceFormatters.simpleDate.string(from: first)) - \(AttendanceFormatters.simpleDate.string(from: last))"
    }

    var coveredDays: [Foundation.Date] {
        if let effectiveDays {
            return effectiveDays.compactMap { AttendanceFormatters.apiDate.date(from: $0) }
        }
        guard let first = firstDay, let last = lastDay, first <= last else { return [] }
        var days: [Foundation.Date] = []
        var cursor = first
        while cursor <= last, days.count < 366 {
            days.append(cursor)
            guard let next = AttendanceFormatters.gregorian.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return days
    }

    private static func day(plain: String?, fallback: String?) -> Foundation.Date? {
        if let plain, let parsed = AttendanceFormatters.apiDate.date(from: plain) {
            return parsed
        }
        guard let fallback, let instant = DateFormatters.parse(fallback) else { return nil }
        guard fallback.hasSuffix("Z") else { return AttendanceFormatters.gregorian.startOfDay(for: instant) }

        var serverCalendar = Calendar(identifier: .gregorian)
        serverCalendar.timeZone = serverTimeZone
        let parts = serverCalendar.dateComponents([.year, .month, .day], from: instant)
        return AttendanceFormatters.gregorian.date(from: parts)
    }
}
