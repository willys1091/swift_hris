import Foundation

struct DashboardResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: DashboardPayload?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode(DashboardPayload.self, "data")
    }
}
