import Foundation

/// Detail pengajuan per modul dari GET /api/my-approval.
/// Field mengikuti payload API hris2 (attendanceDetail / leaveDetail /
/// claimDetail / loanDetail) — beberapa nama lama dipertahankan agar
/// kompatibel dengan respons versi sebelumnya.
struct ApprovalDetail: Decodable, Hashable {
    // attendance request
    let checkIn: String?
    let checkOut: String?
    let attachmentIn: String?
    let attachmentOut: String?

    // umum
    let reason: String?
    let status: String?
    let attachment: String?

    // leave request
    let leaveType: String?
    let leaveTypeName: String?
    let startDate: String?
    let endDate: String?
    let totalDays: String?
    let substitute: String?

    // visit attendance
    let site: String?

    // claim pulsa
    let periodMonth: String?
    let periodYear: String?
    let amount: String?
    let phone: String?
    let purchaseDate: String?
    let remarks: String?

    // loan request
    let loanType: String?
    let amountRequested: String?
    let tenorMonth: String?
    let purpose: String?
    let requestDate: String?

    // nama lama (kompatibilitas)
    let clockIn: String?
    let clockOut: String?
    let number: String?
    let claimNumber: String?
    let nominal: String?

    let isEmpty: Bool

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)

        checkIn = container.flexString("check_in")
        checkOut = container.flexString("check_out")
        attachmentIn = container.flexString("attachment_in")
        attachmentOut = container.flexString("attachment_out")

        reason = container.flexString("reason")
        status = container.flexString("status")
        attachment = container.flexString("attachment")

        leaveType = container.flexString("leave_type")
        leaveTypeName = container.flexString("leave_type_name")
        startDate = container.flexString("start_date")
        endDate = container.flexString("end_date")
        totalDays = container.flexString("total_days")
        substitute = container.flexString("substitute")

        site = container.flexString("site")

        periodMonth = container.flexString("period_month")
        periodYear = container.flexString("period_year")
        amount = container.flexString("amount")
        phone = container.flexString("phone")
        purchaseDate = container.flexString("purchase_date")
        remarks = container.flexString("remarks")

        loanType = container.flexString("loan_type")
        amountRequested = container.flexString("amount_requested")
        tenorMonth = container.flexString("tenor_month")
        purpose = container.flexString("purpose")
        requestDate = container.flexString("request_date")

        clockIn = container.flexString("clock_in")
        clockOut = container.flexString("clock_out")
        number = container.flexString("number")
        claimNumber = container.flexString("claim_number")
        nominal = container.flexString("nominal")

        isEmpty = container.allKeys.isEmpty
    }
}
