import FirebaseCore
import FirebaseMessaging
import Observation
import UIKit
import UserNotifications

@MainActor
@Observable
final class PushNotificationService: NSObject {
    static let shared = PushNotificationService()

    private(set) var isAvailable = false
    private(set) var fcmToken: String?
    var pendingRoute: PushRoute?
    @ObservationIgnored var pendingReferenceId: Int?

    @ObservationIgnored private var api: ApiService?
    @ObservationIgnored private var storage: StorageService?

    private override init() {
        super.init()
    }

    func configure() {
        guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else {
            #if DEBUG
            print("✕ GoogleService-Info.plist tidak ditemukan — push notification dimatikan.")
            #endif
            return
        }

        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }

        isAvailable = true
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
    }

    func attach(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }

        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound])) ?? false

        if granted {
            UIApplication.shared.registerForRemoteNotifications()
        }

        return granted
    }

    func start() async {
        guard isAvailable else { return }
        guard await requestAuthorization() else { return }
        await registerToken()
    }

    func registerToken() async {
        guard isAvailable, let api, storage?.getToken() != nil else { return }

        if fcmToken == nil {
            fcmToken = try? await Messaging.messaging().token()
        }
        guard let fcmToken else { return }

        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String

        do {
            try await api.post("/device-token", body: [
                "token": fcmToken,
                "platform": "ios",
                "device_name": UIDevice.current.model,
                "app_version": version ?? "",
            ])
        } catch {
            #if DEBUG
            print("✕ gagal mendaftarkan device token: \(error)")
            #endif
        }
    }

    func unregisterToken() async {
        guard isAvailable, let api else { return }

        var token = fcmToken
        if token == nil {
            token = try? await Messaging.messaging().token()
        }
        guard let token else { return }

        try? await api.delete("/device-token", body: ["token": token])
        try? await Messaging.messaging().deleteToken()
        fcmToken = nil
    }

    func clearBadge() async {
        try? await UNUserNotificationCenter.current().setBadgeCount(0)
    }
}

extension PushNotificationService: MessagingDelegate {
    nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken token: String?) {
        Task { @MainActor in
            guard let token, token != self.fcmToken else { return }
            self.fcmToken = token
            await self.registerToken()
        }
    }
}

extension PushNotificationService: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound, .badge]
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let userInfo = response.notification.request.content.userInfo
        let route = PushRoute(userInfo: userInfo)
        let referenceId = PushRoute.referenceId(userInfo: userInfo)
        await MainActor.run {
            self.pendingReferenceId = referenceId
            self.pendingRoute = route
        }
    }
}
