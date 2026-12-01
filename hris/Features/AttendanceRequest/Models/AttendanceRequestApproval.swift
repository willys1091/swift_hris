import Foundation

struct AttendanceRequestApproval: Decodable, Hashable {
    let id: Int?
    let stateId: Int?
    let userId: Int?
    let userName: String?
    let status: String?
    let remarks: String?
    let approvalDate: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        stateId = container.flexInt("state_id")
        userId = container.flexInt("user_id")
        userName = container.flexString("user_name")
        status = container.flexString("status")
        remarks = container.flexString("remarks")
        approvalDate = container.flexString("approval_date")
    }
}
