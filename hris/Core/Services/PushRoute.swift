import Foundation

nonisolated enum PushRoute: String, Hashable {
    case notification
    case approval
    case attendanceRequest = "attendance-request"
    case leaveRequest = "leave-request"
    case claimMobile = "claim-mobile"
    case visitAttendance = "visit-attendance"
    case news
    case performanceReview = "performance-review"
    case performanceResult = "performance-result"

    init(userInfo: [AnyHashable: Any]) {
        let type = (userInfo["type"] as? String) ?? (userInfo["action_url"] as? String) ?? ""
        self = PushRoute(rawValue: type) ?? .notification
    }

    static func referenceId(userInfo: [AnyHashable: Any]) -> Int? {
        switch userInfo["reference_id"] {
        case let value as Int: value
        case let value as String: Int(value.trimmingCharacters(in: .whitespacesAndNewlines))
        default: nil
        }
    }
}
