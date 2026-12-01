import Foundation

struct PerformanceCycle: Decodable, Hashable {
    let id: Int
    let name: String
    let periodStart: String?
    let periodEnd: String?
    let reviewStart: String?
    let reviewEnd: String?
    let status: String?

    var isOpen: Bool { status?.lowercased() == "open" }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        name = container.flexString("name") ?? ""
        periodStart = container.flexString("period_start")
        periodEnd = container.flexString("period_end")
        reviewStart = container.flexString("review_start")
        reviewEnd = container.flexString("review_end")
        status = container.flexString("status")
    }

    init(
        id: Int,
        name: String,
        periodStart: String? = nil,
        periodEnd: String? = nil,
        reviewStart: String? = nil,
        reviewEnd: String? = nil,
        status: String? = nil
    ) {
        self.id = id
        self.name = name
        self.periodStart = periodStart
        self.periodEnd = periodEnd
        self.reviewStart = reviewStart
        self.reviewEnd = reviewEnd
        self.status = status
    }
}
