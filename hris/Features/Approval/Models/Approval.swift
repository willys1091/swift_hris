import Foundation

struct Approval: Decodable, Identifiable, Hashable {
    let headerId: Int?
    let approvalId: Int?
    let module: String?
    let stateId: Int?
    let requester: String?
    let createdAt: String?
    let acts: [ApprovalAct]?
    let detail: ApprovalDetail?

    init(
        headerId: Int? = nil,
        approvalId: Int? = nil,
        module: String? = nil,
        stateId: Int? = nil,
        requester: String? = nil,
        createdAt: String? = nil,
        acts: [ApprovalAct]? = nil,
        detail: ApprovalDetail? = nil
    ) {
        self.headerId = headerId
        self.approvalId = approvalId
        self.module = module
        self.stateId = stateId
        self.requester = requester
        self.createdAt = createdAt
        self.acts = acts
        self.detail = detail
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        headerId = container.flexInt("header_id")
        approvalId = container.flexInt("approval_id")
        module = container.flexString("module")
        stateId = container.flexInt("state_id")
        requester = container.flexString("requester")
        createdAt = container.flexString("created_at")
        acts = container.flexDecode([ApprovalAct].self, "acts")
        detail = container.flexDecode(ApprovalDetail.self, "detail")
    }

    var id: Int? { headerId }

    var status: String {
        if let acts, !acts.isEmpty { return "Pending" }
        return "Processed"
    }

    var isPending: Bool {
        status == "Pending"
    }

    /// Ada lampiran yang bisa dibuka di detail. Dipakai kartu daftar supaya
    /// approver tahu mana pengajuan yang berbukti tanpa membuka satu per satu.
    var hasAttachment: Bool {
        guard let detail else { return false }
        return [detail.attachmentIn, detail.attachmentOut, detail.attachment]
            .contains { AttachmentItem(label: "", path: $0) != nil }
    }

    var formattedModule: String {
        Approval.formatModule(module)
    }

    static func formatModule(_ module: String?) -> String {
        guard let module, !module.isEmpty else { return L10n.Approval.unknown }
        let formatted = module
            .components(separatedBy: "_")
            .map { $0.capitalize() }
            .joined(separator: " ")
        return L10n.Approval.filterLabel(formatted)
    }
}
