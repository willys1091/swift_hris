import Foundation

struct ApprovalListResponse: Decodable {
    let code: Int?
    let message: String?
    let meta: ApprovalMeta?
    let payload: [Approval]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        meta = container.flexDecode(ApprovalMeta.self, "meta")
        payload = container.flexDecode([Approval].self, "payload") ?? container.flexDecode([Approval].self, "data")
    }
}
