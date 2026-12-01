import Foundation

struct LeaveTypeResponse: Decodable {
    let code: Int?
    let message: String?
    let data: [LeaveType]?
    let meta: LeaveTypeMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        data = container.flexDecode([LeaveType].self, "data")
        meta = container.flexDecode(LeaveTypeMeta.self, "meta")
    }
}
