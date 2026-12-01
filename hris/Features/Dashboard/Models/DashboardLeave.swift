import Foundation

struct DashboardLeave: Decodable {
    let id: Int?
    let startDate: String?
    let endDate: String?
    let user: DashboardLeaveUser?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        startDate = container.flexString("start_date")
        endDate = container.flexString("end_date")
        user = container.flexDecode(DashboardLeaveUser.self, "user")
    }
}
