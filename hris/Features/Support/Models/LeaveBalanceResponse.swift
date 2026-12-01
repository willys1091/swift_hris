import Foundation

struct LeaveBalanceResponse: Decodable, Identifiable {
    let id: Int
    let leaveTypeId: Int
    let leaveTypeName: String
    let periodStart: String
    let periodEnd: String
    let carryPeriodEnd: String?
    let allocatedDays: Int
    let usedDays: Int
    let remainingDays: Int
    let createdAt: String
    let updatedAt: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        leaveTypeId = container.flexInt("leave_type_id") ?? 0
        leaveTypeName = container.flexString("leave_type_name") ?? ""
        periodStart = container.flexString("period_start") ?? ""
        periodEnd = container.flexString("period_end") ?? ""
        carryPeriodEnd = container.flexString("carry_period_end")
        allocatedDays = container.flexInt("allocated_days") ?? 0
        usedDays = container.flexInt("used_days") ?? 0
        remainingDays = container.flexInt("remaining_days") ?? 0
        createdAt = container.flexString("created_at") ?? ""
        updatedAt = container.flexString("updated_at") ?? ""
    }
}
