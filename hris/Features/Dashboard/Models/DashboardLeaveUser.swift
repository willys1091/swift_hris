import Foundation

struct DashboardLeaveUser: Decodable {
    let id: Int?
    let name: String?
    let photo: String?
    let designation: String?
    let department: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        name = container.flexString("name")
        photo = container.flexString("photo")
        designation = container.flexString("designation")
        department = container.flexString("department")
    }
}
