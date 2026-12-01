import Foundation

struct AttendanceResponse: Decodable {
    let code: Int?
    let message: String?
    let meta: AttendanceMeta?
    let payload: [AttendanceModel]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        meta = container.flexDecode(AttendanceMeta.self, "meta")
        payload = container.flexDecode([AttendanceModel].self, "data")
    }
}
