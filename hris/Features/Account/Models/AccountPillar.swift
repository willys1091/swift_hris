import Foundation

struct AccountPillar: Decodable {
    let pillarColor: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        pillarColor = container.flexString("pillar_color")
    }
}
