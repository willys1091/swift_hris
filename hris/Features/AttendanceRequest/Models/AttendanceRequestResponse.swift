import Foundation

struct AttendanceRequestResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [AttendanceRequestModel]?
    let meta: AttendanceRequestMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([AttendanceRequestModel].self, "data")
        meta = container.flexDecode(AttendanceRequestMeta.self, "meta")
    }
}
