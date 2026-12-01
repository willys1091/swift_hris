import Foundation

struct VisitAttendanceResponse: Decodable {
    let code: Int?
    let message: String?
    let payload: [VisitAttendanceModel]?
    let meta: VisitAttendanceMeta?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        payload = container.flexDecode([VisitAttendanceModel].self, "data")
        meta = container.flexDecode(VisitAttendanceMeta.self, "meta")
    }
}
