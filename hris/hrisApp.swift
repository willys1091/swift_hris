import SwiftUI

@main
struct HrisApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var dependencies = AppDependencies()
    @State private var languageManager = LanguageManager.shared
    @AppStorage(AppAppearance.storageKey) private var appearance = AppAppearance.system.rawValue

    var body: some Scene {
        WindowGroup {
            RootView()
                // Dynamic Type dibuka sampai accessibility2. Di atas itu, tinggi
                // tetap seperti tombol 50pt dan avatar 48pt mulai terpotong, jadi
                // dibatasi ketimbang merusak tata letak.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .preferredColorScheme(AppAppearance(rawValue: appearance)?.colorScheme)
                .environment(languageManager)
                .environment(dependencies)
                .environment(dependencies.sessionManager)
                .environment(dependencies.authViewModel)
                .environment(dependencies.appVersionViewModel)
                .environment(dependencies.session.dashboardViewModel)
                .environment(dependencies.session.attendanceViewModel)
                .environment(dependencies.session.attendanceRequestViewModel)
                .environment(dependencies.session.leaveRequestViewModel)
                .environment(dependencies.session.approvalViewModel)
                .environment(dependencies.session.claimMobileViewModel)
                .environment(dependencies.session.visitAttendanceViewModel)
                .environment(dependencies.session.accountViewModel)
                .environment(dependencies.session.newsViewModel)
                .environment(dependencies.session.notificationViewModel)
                .environment(dependencies.session.faqViewModel)
                .environment(dependencies.session.leaveTypeViewModel)
                .environment(dependencies.session.leaveBalanceViewModel)
                .environment(dependencies.session.configViewModel)
                .environment(dependencies.session.moduleAccessViewModel)
                .environment(dependencies.session.performanceViewModel)
                .environment(dependencies.session.teamViewModel)
        }
    }
}
