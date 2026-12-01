import Foundation

struct VisitSiteResponse: Decodable {
    let code: Int?
    let message: String?
    let data: [VisitSite]
    let meta: VisitSiteMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        data = container.flexDecode([VisitSite].self, "data") ?? []
        meta = container.flexDecode(VisitSiteMeta.self, "meta")
    }
}
