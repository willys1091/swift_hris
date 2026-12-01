import Foundation

struct AccountPersonal: Decodable {
    let birthDate: String?
    let gender: String?
    let bloodGroup: String?
    let height: String?
    let weight: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        birthDate = container.flexString("birth_date")
        gender = container.flexString("gender")
        bloodGroup = container.flexString("blood_group")
        height = container.flexString("height")
        weight = container.flexString("weight")
    }
}
