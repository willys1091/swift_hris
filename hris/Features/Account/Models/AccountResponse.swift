import Foundation

struct AccountResponse: Decodable {
    let payload: AccountPayload?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        payload = container.flexDecode(AccountPayload.self, "data")
    }
}
