import SwiftUI

enum QuickCreateRoute: String, CaseIterable, Hashable, Identifiable {
    case attendanceRequest
    case leave
    case visit
    case claim

    var id: String { rawValue }

    var module: String {
        switch self {
        case .attendanceRequest: "attendance_request"
        case .leave: "leave_request"
        case .visit: "visit_attendance"
        case .claim: "claim"
        }
    }

    var title: String {
        switch self {
        case .attendanceRequest: L10n.Dashboard.quickAttendanceRequest
        case .leave: L10n.Dashboard.quickLeave
        case .visit: L10n.Dashboard.quickVisit
        case .claim: L10n.Dashboard.quickMobile
        }
    }

    var icon: String {
        switch self {
        case .attendanceRequest: "text.badge.plus"
        case .leave: "airplane.departure"
        case .visit: "mappin.and.ellipse"
        case .claim: "iphone"
        }
    }


    static func available(_ access: ModuleAccessViewModel) -> [QuickCreateRoute] {
        allCases.filter { access.has($0.module) }
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .attendanceRequest: AttendanceRequestFormScreen()
        case .leave: LeaveRequestFormScreen()
        case .visit: VisitAttendanceFormScreen()
        case .claim: ClaimMobileFormScreen()
        }
    }
}
