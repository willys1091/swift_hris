import Foundation

struct Substitute: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let department: String?
    let designation: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        name = container.flexString("name") ?? ""
        department = container.flexString("department")
        designation = container.flexString("designation")
    }
}
