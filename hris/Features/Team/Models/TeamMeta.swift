import Foundation

struct TeamMeta: Decodable {
    let date: String?
    let page: Int?
    let limit: Int?
    let total: Int?
    let hasMore: Bool?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        date = container.flexString("date")
        page = container.flexInt("page")
        limit = container.flexInt("limit")
        total = container.flexInt("total")
        hasMore = container.flexBool("has_more")
    }
}
