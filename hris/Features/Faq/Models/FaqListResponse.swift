import Foundation

struct FaqListResponse: Decodable {
    let data: [FaqItem]

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        data = container.flexDecode([FaqItem].self, "data") ?? []
    }
}
