import Foundation

struct AttendanceMeta: Decodable {
    let nextCursor: String?
    let hasMore: Bool?
    let limit: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        nextCursor = container.flexString("next_cursor")
        hasMore = container.flexBool("has_more")
        limit = container.flexString("limit")
    }
}
