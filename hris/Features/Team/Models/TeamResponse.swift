import Foundation

struct TeamResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [TeamMember]?
    let meta: TeamMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([TeamMember].self, "data")
        meta = container.flexDecode(TeamMeta.self, "meta")
    }
}
