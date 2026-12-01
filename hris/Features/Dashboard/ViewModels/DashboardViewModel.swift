import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    private let api: ApiService
    private let storage: StorageService

    var birthdays: [DashboardBirthday] = []
    var leaves: [DashboardLeave] = []
    var isLoadingInfo = false
    var errorMessage: String?

    /// Sekali saja per sesi: skeleton + animasi masuk Dashboard. Layarnya
    /// dibangun ulang setiap tab Home dipilih (lihat MainTabView.resetStack),
    /// jadi penanda ini harus hidup di luar View.
    var hasLoadedOnce = false
    private var loadedDay: String?

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func fetchDashboardEvents() async {
        isLoadingInfo = true
        errorMessage = nil
        defer { isLoadingInfo = false }
        let today = Self.todayFormatter.string(from: Foundation.Date())
        loadedDay = today
        do {
            async let birthdayRequest = api.get("/eventsByDate", query: ["type": "birthday", "date": today])
            async let leaveRequest = api.get("/eventsByDate", query: ["type": "leave", "date": today])
            let (birthdayData, leaveData) = try await (birthdayRequest, leaveRequest)
            let birthdayResponse = try api.decode(DashboardResponse.self, from: birthdayData)
            let leaveResponse = try api.decode(DashboardResponse.self, from: leaveData)
            birthdays = birthdayResponse.payload?.birthday ?? []
            leaves = leaveResponse.payload?.leave ?? []
        } catch ApiError.unauthorized {
            birthdays = []
            leaves = []
            errorMessage = L10n.Dashboard.sessionExpired
        } catch {
            errorMessage = L10n.Dashboard.loadEmployeeInfoFailed
        }
    }

    func refreshIfDayChanged() async {
        guard let loadedDay, loadedDay != Self.todayFormatter.string(from: Foundation.Date()) else { return }
        await fetchDashboardEvents()
    }

    private static let todayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
