import Foundation

struct DashboardBirthday: Decodable {
    let id: Int?
    let name: String?
    let birthDate: String?
    let photo: String?
    let designation: String?
    let department: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        name = container.flexString("name")
        birthDate = container.flexString("birth_date")
        photo = container.flexString("photo")
        designation = container.flexString("designation")
        department = container.flexString("department")
    }
}
