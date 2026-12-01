import Foundation

struct LeavePreview: Decodable, Equatable {
    let effectiveDays: Int
    let tracksBalance: Bool
    let remaining: Int?
    let remainingAfter: Int?
    let warning: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        effectiveDays = container.flexInt("effective_days") ?? 0
        tracksBalance = container.flexBool("tracks_balance") ?? false
        remaining = container.flexInt("remaining")
        remainingAfter = container.flexInt("remaining_after")
        warning = container.flexString("warning")
    }
}

struct LeavePreviewResponse: Decodable {
    let data: LeavePreview?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        data = container.flexDecode(LeavePreview.self, "data")
    }
}
