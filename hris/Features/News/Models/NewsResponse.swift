import Foundation

struct NewsResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [NewsPayload]?
    let meta: NewsMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([NewsPayload].self, "data")
        meta = container.flexDecode(NewsMeta.self, "meta")
    }
}
