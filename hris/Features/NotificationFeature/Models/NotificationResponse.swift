import Foundation

struct NotificationResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [NotificationItem]?
    let meta: NotificationMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([NotificationItem].self, "data")
            ?? container.flexDecode([NotificationItem].self, "payload")
        meta = container.flexDecode(NotificationMeta.self, "meta")
    }
}
