import Foundation

struct AccountAddress: Decodable {
    let address1: String?
    let address2: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        address1 = container.flexString("address1")
        address2 = container.flexString("address2")
    }
}
