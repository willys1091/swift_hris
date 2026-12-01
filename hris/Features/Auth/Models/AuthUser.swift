import Foundation

struct AuthUser: Decodable {
    let id: Int?
    let name: String?
    let email: String?
    let phone: String?
    let token: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        name = container.flexString("name")
        email = container.flexString("email")
        phone = container.flexString("phone")
        token = container.flexString("token")
    }

    init(json: [String: Any]) {
        if let value = json["id"] as? Int {
            id = value
        } else if let value = json["id"] as? Double {
            id = Int(value)
        } else if let value = json["id"] as? String {
            id = Int(value)
        } else {
            id = nil
        }
        name = json["name"] as? String
        email = json["email"] as? String
        phone = json["phone"] as? String
        token = json["token"] as? String
    }

    func toJson() -> [String: Any] {
        var json: [String: Any] = [:]
        if let id { json["id"] = id }
        if let name { json["name"] = name }
        if let email { json["email"] = email }
        if let phone { json["phone"] = phone }
        if let token { json["token"] = token }
        return json
    }
}
