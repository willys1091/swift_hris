import SwiftUI

struct DashboardQuickItem: Identifiable {
    let title: String
    let icon: String
    let color: Color
    let module: String

    var id: String { title }

    static let all: [DashboardQuickItem] = [
        DashboardQuickItem(title: "Attendance", icon: "calendar.badge.checkmark", color: AppColors.quickAttendance, module: "attendance"),
        DashboardQuickItem(title: "Log", icon: "list.bullet.rectangle", color: AppColors.quickLog, module: "attendance"),
        DashboardQuickItem(title: "Attendance Request", icon: "text.badge.plus", color: AppColors.quickRequest, module: "attendance_request"),
        DashboardQuickItem(title: "Leave", icon: "airplane.departure", color: AppColors.quickLeave, module: "leave_request"),
        DashboardQuickItem(title: "Visit", icon: "mappin.and.ellipse", color: AppColors.quickVisit, module: "visit_attendance"),
        DashboardQuickItem(title: "Mobile", icon: "iphone", color: AppColors.quickMobile, module: "claim"),
        DashboardQuickItem(title: "Performance", icon: "chart.line.uptrend.xyaxis", color: AppColors.quickPerformance, module: "performance"),
        DashboardQuickItem(title: "News", icon: "newspaper", color: AppColors.categoryPolicy, module: "news")
    ]
}
