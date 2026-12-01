import Observation

/// View model yang memegang data milik user yang sedang login.
///
/// Dikelompokkan supaya bisa diganti utuh lewat `AppDependencies.startNewSession()`.
struct SessionViewModels {
    let dashboardViewModel: DashboardViewModel
    let attendanceViewModel: AttendanceViewModel
    let attendanceRequestViewModel: AttendanceRequestViewModel
    let leaveRequestViewModel: LeaveRequestViewModel
    let approvalViewModel: ApprovalViewModel
    let claimMobileViewModel: ClaimMobileViewModel
    let visitAttendanceViewModel: VisitAttendanceViewModel
    let accountViewModel: AccountViewModel
    let newsViewModel: NewsViewModel
    let notificationViewModel: NotificationViewModel
    let faqViewModel: FaqViewModel
    let leaveTypeViewModel: LeaveTypeViewModel
    let leaveBalanceViewModel: LeaveBalanceViewModel
    let configViewModel: ConfigViewModel
    let moduleAccessViewModel: ModuleAccessViewModel
    let performanceViewModel: PerformanceViewModel
    let teamViewModel: TeamViewModel

    init(api: ApiService, storage: StorageService) {
        dashboardViewModel = DashboardViewModel(api: api, storage: storage)
        attendanceViewModel = AttendanceViewModel(api: api, storage: storage)
        attendanceRequestViewModel = AttendanceRequestViewModel(api: api, storage: storage)
        leaveRequestViewModel = LeaveRequestViewModel(api: api, storage: storage)
        approvalViewModel = ApprovalViewModel(api: api, storage: storage)
        claimMobileViewModel = ClaimMobileViewModel(api: api, storage: storage)
        visitAttendanceViewModel = VisitAttendanceViewModel(api: api, storage: storage)
        accountViewModel = AccountViewModel(api: api, storage: storage)
        newsViewModel = NewsViewModel(api: api, storage: storage)
        notificationViewModel = NotificationViewModel(api: api, storage: storage)
        faqViewModel = FaqViewModel(api: api, storage: storage)
        leaveTypeViewModel = LeaveTypeViewModel(api: api, storage: storage)
        leaveBalanceViewModel = LeaveBalanceViewModel(api: api, storage: storage)
        configViewModel = ConfigViewModel(api: api, storage: storage)
        moduleAccessViewModel = ModuleAccessViewModel(api: api, storage: storage)
        performanceViewModel = PerformanceViewModel(api: api, storage: storage)
        teamViewModel = TeamViewModel(api: api, storage: storage)
    }
}

@MainActor
@Observable
final class AppDependencies {
    let storage: StorageService
    let sessionManager: SessionManager
    let api: ApiService

    let authViewModel: AuthViewModel
    let appVersionViewModel: AppVersionViewModel

    /// Diganti instance baru tiap kali user login (`startNewSession`).
    ///
    /// View model hidup selama aplikasi hidup, jadi tanpa ini user yang login
    /// sesudah user lain logout melihat nama, approval, saldo cuti, dst. milik
    /// user sebelumnya sampai layarnya di-refresh. Respons request lama yang
    /// baru tiba jatuh ke instance lama yang sudah tidak dipakai.
    private(set) var session: SessionViewModels

    init() {
        let storage = StorageService()
        let sessionManager = SessionManager()
        let api = ApiService(storage: storage, sessionManager: sessionManager)
        self.storage = storage
        self.sessionManager = sessionManager
        self.api = api
        authViewModel = AuthViewModel(api: api, storage: storage)
        appVersionViewModel = AppVersionViewModel(api: api, storage: storage)
        session = SessionViewModels(api: api, storage: storage)
        PushNotificationService.shared.attach(api: api, storage: storage)
    }

    func startNewSession() {
        session = SessionViewModels(api: api, storage: storage)
    }
}
