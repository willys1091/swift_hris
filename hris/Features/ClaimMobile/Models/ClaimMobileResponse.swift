import Foundation

struct ClaimMobileResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [ClaimMobile]?
    let meta: ClaimMobileMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([ClaimMobile].self, "data")
        meta = container.flexDecode(ClaimMobileMeta.self, "meta")
    }
}
