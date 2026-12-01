import Foundation

struct AuthResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: AuthUser?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode(AuthUser.self, "data")
    }
}
