import Foundation

struct AttendanceModel: Decodable, Identifiable {
    let id: Int?
    let userId: Int?
    let shiftId: Int?
    let shiftName: String?
    let type: String?
    let date: Foundation.Date?
    let checkInOut: Foundation.Date?
    let lateTime: Int?
    let status: String?
    let ipAddress: String?
    let location: String?
    let longitude: Double?
    let latitude: Double?
    let selfie: String?
    let notes: String?
    let companyId: Int?
    let branchId: Int?
    let createdAt: Foundation.Date?
    let updatedAt: Foundation.Date?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        id = container.flexInt("id")
        userId = container.flexInt("user_id")
        shiftId = container.flexInt("shift_id")
        shiftName = container.flexString("shift_name")
        type = container.flexString("type")
        date = DateFormatters.parse(container.flexString("date"))
        checkInOut = DateFormatters.parse(container.flexString("check_in_out"))
        lateTime = container.flexInt("late_time")
        status = container.flexString("status")
        ipAddress = container.flexString("ip_address")
        location = container.flexString("location")
        longitude = container.flexDouble("longitude")
        latitude = container.flexDouble("latitude")
        selfie = container.flexString("selfie")
        notes = container.flexString("notes")
        companyId = container.flexInt("company_id")
        branchId = container.flexInt("branch_id")
        createdAt = DateFormatters.parse(container.flexString("created_at"))
        updatedAt = DateFormatters.parse(container.flexString("updated_at"))
    }

    var logDate: Foundation.Date? {
        date ?? checkInOut
    }

    var formattedTime: String {
        guard let checkInOut else { return "-" }
        return AttendanceFormatters.time.string(from: checkInOut)
    }

    var isCheckIn: Bool {
        type == "in"
    }
}
