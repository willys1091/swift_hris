import Foundation

struct LeaveTypeMeta: Decodable {
    let nextCursor: String?
    let hasMore: Bool?
    let limit: Int?
    let weekendDays: [String]?
    let holidays: [HolidayRange]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        nextCursor = container.flexString("next_cursor")
        hasMore = container.flexBool("has_more")
        limit = container.flexInt("limit")
        weekendDays = container.flexDecode([String].self, "weekend_days")
        holidays = container.flexDecode([HolidayRange].self, "holidays")
    }
}
