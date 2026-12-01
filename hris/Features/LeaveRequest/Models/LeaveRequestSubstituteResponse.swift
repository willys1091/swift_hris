import Foundation

struct LeaveRequestSubstituteResponse: Decodable {
    let code: Int?
    let message: String?
    let data: [Substitute]
    let meta: LeaveRequestSubstituteMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        data = container.flexDecode([Substitute].self, "data") ?? []
        meta = container.flexDecode(LeaveRequestSubstituteMeta.self, "meta")
    }
}
