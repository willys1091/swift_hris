import Foundation

struct ApprovalAct: Decodable, Hashable {
    let id: Int?
    let approvalId: Int?
    let name: String?
    let nextState: String?
    let status: String?
    let apvStatus: String?
    let icon: String?
    let color: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        approvalId = container.flexInt("approval_id")
        name = container.flexString("name")
        nextState = container.flexString("next_state")
        status = container.flexString("status")
        apvStatus = container.flexString("apv_status")
        icon = container.flexString("icon")
        color = container.flexString("color")
    }
}
