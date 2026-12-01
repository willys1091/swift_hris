import Foundation

struct NewsDetailResponse: Decodable {
    let data: NewsPayload?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        data = container.flexDecode(NewsPayload.self, "data")
    }
}
