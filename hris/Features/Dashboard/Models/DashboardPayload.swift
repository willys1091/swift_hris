import Foundation

struct DashboardPayload: Decodable {
    let birthday: [DashboardBirthday]?
    let leave: [DashboardLeave]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        birthday = container.flexDecode([DashboardBirthday].self, "birthday")
        leave = container.flexDecode([DashboardLeave].self, "leave")
    }
}
