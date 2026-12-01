import Foundation

struct VisitAttendanceModel: Decodable, Identifiable, Hashable {
    let id: Int
    let siteId: Int?
    let siteName: String?
    let siteAddress: String?
    let date: String?
    let isCheckIn: Bool?
    let checkIn: String?
    let attachmentIn: String?
    let isCheckOut: Bool?
    let checkOut: String?
    let attachmentOut: String?
    let reason: String?
    let status: String?
    let stateId: Int?
    let createdAt: String?
    let updatedAt: String?
    let approvals: [VisitAttendanceApproval]?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id") ?? 0
        siteId = container.flexInt("site_id")
        siteName = container.flexString("site_name")
        siteAddress = container.flexString("site_address")
        date = container.flexString("date")
        isCheckIn = container.flexBool("is_check_in")
        checkIn = container.flexString("check_in")
        attachmentIn = container.flexString("attachment_in")
        isCheckOut = container.flexBool("is_check_out")
        checkOut = container.flexString("check_out")
        attachmentOut = container.flexString("attachment_out")
        reason = container.flexString("reason")
        status = container.flexString("status")
        stateId = container.flexInt("state_id")
        createdAt = container.flexString("created_at")
        updatedAt = container.flexString("updated_at")
        approvals = container.flexDecode([VisitAttendanceApproval].self, "approvals")
    }

    init(
        id: Int,
        siteId: Int? = nil,
        siteName: String? = nil,
        siteAddress: String? = nil,
        date: String? = nil,
        isCheckIn: Bool? = nil,
        checkIn: String? = nil,
        attachmentIn: String? = nil,
        isCheckOut: Bool? = nil,
        checkOut: String? = nil,
        attachmentOut: String? = nil,
        reason: String? = nil,
        status: String? = nil,
        stateId: Int? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil,
        approvals: [VisitAttendanceApproval]? = nil
    ) {
        self.id = id
        self.siteId = siteId
        self.siteName = siteName
        self.siteAddress = siteAddress
        self.date = date
        self.isCheckIn = isCheckIn
        self.checkIn = checkIn
        self.attachmentIn = attachmentIn
        self.isCheckOut = isCheckOut
        self.checkOut = checkOut
        self.attachmentOut = attachmentOut
        self.reason = reason
        self.status = status
        self.stateId = stateId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.approvals = approvals
    }
}
