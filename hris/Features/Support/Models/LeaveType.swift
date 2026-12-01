import Foundation

struct LeaveType: Decodable, Identifiable, Hashable {
    let id: Int
    let code: String?
    let name: String
    let type: String?
    let quotaDays: Int?
    let accrual: String?
    let periodBasis: String?
    let carryForward: Bool
    let maxCarryForward: Int?
    let carryExpiryDays: Int?
    let advanceNoticeDays: Int
    let advanceNoticeType: String
    let validBeforeDays: Int
    let validAfterDays: Int
    let maxRequestDays: Int
    let maxRequestType: String
    let requireAttachment: Bool
    let minServiceMonths: Int
    let affectPayroll: Bool

    var hasAdvanceNotice: Bool { advanceNoticeDays > 0 }
    var isWorkingNotice: Bool { advanceNoticeType == "working" }
    var hasValidRange: Bool { validBeforeDays > 0 || validAfterDays > 0 }
    var hasMaxDays: Bool { maxRequestDays > 0 }
    var isWorkingMaxDays: Bool { maxRequestType == "working" }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        code = container.flexString("code")
        name = container.flexString("name") ?? ""
        type = container.flexString("type")
        quotaDays = container.flexInt("quota_days")
        accrual = container.flexString("accrual")
        periodBasis = container.flexString("period_basis")
        carryForward = container.flexBool("carry_forward") ?? false
        maxCarryForward = container.flexInt("max_carry_forward")
        carryExpiryDays = container.flexInt("carry_expiry_days")
        advanceNoticeDays = container.flexInt("advance_notice_days") ?? 0
        advanceNoticeType = container.flexString("advance_notice_type") ?? "calendar"
        validBeforeDays = container.flexInt("valid_before_days") ?? 0
        validAfterDays = container.flexInt("valid_after_days") ?? 0
        maxRequestDays = container.flexInt("max_request_days") ?? 0
        // Server lama belum mengirim max_request_type; kosong/nilai lain dianggap kalender.
        maxRequestType = container.flexString("max_request_type") == "working" ? "working" : "calendar"
        requireAttachment = container.flexBool("require_attachment") ?? false
        minServiceMonths = container.flexInt("min_service_months") ?? 0
        affectPayroll = container.flexBool("affect_payroll") ?? false
    }

    static func == (lhs: LeaveType, rhs: LeaveType) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
