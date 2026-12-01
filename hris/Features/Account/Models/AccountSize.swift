import Foundation

struct AccountSize: Decodable {
    let dress: String?
    let pants: String?
    let shoes: Int?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        dress = container.flexString("dress")
        pants = container.flexString("pants")
        shoes = container.flexInt("shoes")
    }
}
