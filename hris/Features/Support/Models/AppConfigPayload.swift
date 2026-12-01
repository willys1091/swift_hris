import Foundation

struct AppConfigPayload: Decodable {
    let id: Int?
    let key: String?
    let value: String?

    var asBool: Bool { value == "1" || value?.lowercased() == "true" }
    var asInt: Int? { value.flatMap { Int($0) } }
    var asDouble: Double? { value.flatMap { Double($0) } }
    var asString: String? { value }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        key = container.flexString("key")
        value = container.flexString("value")
    }
}
