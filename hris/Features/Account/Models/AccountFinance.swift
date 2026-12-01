import Foundation

struct AccountFinance: Decodable {
    let bankName: String?
    let bankAccount: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        bankName = container.flexString("bank_name")
        bankAccount = container.flexString("bank_account")
    }
}
