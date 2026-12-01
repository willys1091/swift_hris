import Foundation

struct LeaveRequestSubstituteMeta: Decodable {
    let nextCursor: String?
    let hasMore: Bool?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        nextCursor = container.flexString("next_cursor")
        hasMore = container.flexBool("has_more")
    }
}
