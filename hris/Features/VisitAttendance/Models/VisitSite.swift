import Foundation

struct VisitSite: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let address: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        name = container.flexString("name") ?? ""
        address = container.flexString("address") ?? ""
    }

    init(id: Int, name: String, address: String = "") {
        self.id = id
        self.name = name
        self.address = address
    }
}
