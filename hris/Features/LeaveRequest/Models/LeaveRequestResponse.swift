import Foundation

struct LeaveRequestResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [LeaveRequest]?
    let meta: LeaveRequestMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([LeaveRequest].self, "data")
        meta = container.flexDecode(LeaveRequestMeta.self, "meta")
    }
}
