import Foundation

struct PerformanceEnvelope<Payload: Decodable>: Decodable {
    let code: Int?
    let message: String?
    let payload: Payload?
    let pendingCount: Int?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode(Payload.self, "data")
        let meta = try? container.nestedContainer(keyedBy: AnyCodingKey.self, forKey: AnyCodingKey("meta"))
        pendingCount = meta?.flexInt("pending_count")
    }
}

struct PerformanceCount: Decodable {
    let count: Int

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        count = container.flexInt("count") ?? 0
    }
}
