import Foundation

struct AccountPayload: Decodable {
    let basic: AccountBasic?
    let job: AccountJob?
    let pillar: AccountPillar?
    let personal: AccountPersonal?
    let address: AccountAddress?
    let emergency: AccountEmergency?
    let size: AccountSize?
    let finance: AccountFinance?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        basic = container.flexDecode(AccountBasic.self, "basic")
        job = container.flexDecode(AccountJob.self, "job")
        pillar = container.flexDecode(AccountPillar.self, "pillar")
        personal = container.flexDecode(AccountPersonal.self, "personal")
        address = container.flexDecode(AccountAddress.self, "address")
        emergency = container.flexDecode(AccountEmergency.self, "emergency")
        size = container.flexDecode(AccountSize.self, "size")
        finance = container.flexDecode(AccountFinance.self, "finance")
    }
}
