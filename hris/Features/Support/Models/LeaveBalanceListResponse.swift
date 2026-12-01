import Foundation

struct LeaveBalanceListResponse: Decodable {
    let code: Int?
    let message: String?
    let data: [LeaveBalanceResponse]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        code = container.flexInt("code")
        message = container.flexString("message")
        data = container.flexDecode([LeaveBalanceResponse].self, "data")
    }
}
