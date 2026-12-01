import Foundation

struct ClaimMobile: Decodable, Identifiable, Hashable {
    let id: Int
    let phone: String?
    let purchaseDate: String?
    let periodMonth: Int?
    let periodYear: Int?
    let amount: String?
    let remarks: String?
    let attachment: String?
    let status: String?
    let approvalId: Int?
    let approvals: [ClaimApproval]?
    let createdAt: String?
    let updatedAt: String?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        phone = container.flexString("phone")
        purchaseDate = container.flexString("purchase_date")
        periodMonth = container.flexInt("period_month")
        periodYear = container.flexInt("period_year")
        amount = container.flexString("amount")
        remarks = container.flexString("remarks")
        attachment = container.flexString("attachment")
        status = container.flexString("status")
        approvalId = container.flexInt("approval_id")
        approvals = container.flexDecode([ClaimApproval].self, "approvals")
        createdAt = container.flexString("created_at")
        updatedAt = container.flexString("updated_at")
    }

    init(
        id: Int,
        phone: String? = nil,
        purchaseDate: String? = nil,
        periodMonth: Int? = nil,
        periodYear: Int? = nil,
        amount: String? = nil,
        remarks: String? = nil,
        attachment: String? = nil,
        status: String? = nil,
        approvalId: Int? = nil,
        approvals: [ClaimApproval]? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.phone = phone
        self.purchaseDate = purchaseDate
        self.periodMonth = periodMonth
        self.periodYear = periodYear
        self.amount = amount
        self.remarks = remarks
        self.attachment = attachment
        self.status = status
        self.approvalId = approvalId
        self.approvals = approvals
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
