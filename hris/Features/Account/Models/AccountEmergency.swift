import Foundation

struct AccountEmergency: Decodable {
    let name: String?
    let relationship: String?
    let phone: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        name = container.flexString("name")
        relationship = container.flexString("relationship")
        phone = container.flexString("phone")
    }
}
