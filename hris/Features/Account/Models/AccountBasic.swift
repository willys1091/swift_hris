import Foundation

struct AccountBasic: Decodable {
    let name: String?
    let email: String?
    let phone: String?
    let photo: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        name = container.flexString("name")
        email = container.flexString("email")
        phone = container.flexString("phone")
        photo = container.flexString("photo")
    }
}
