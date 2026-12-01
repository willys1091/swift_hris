import Foundation
import WidgetKit

/// Ringkasan absensi hari ini yang dibagi app ke widget.
///
/// Widget sengaja tidak memanggil API sendiri: itu berarti token harus ikut
/// dibagikan lewat Keychain group, dan hasilnya widget bisa menampilkan data
/// yang berbeda dari app. Jadi app yang menulis ringkasan ini setiap kali
/// datanya berubah, widget cuma membacanya.
struct AttendanceWidgetSnapshot: Codable, Equatable {
    /// Tanggal kerja lokal, format yyyy-MM-dd. Dipakai widget untuk memastikan
    /// ringkasan yang tersimpan memang milik hari ini, bukan sisa hari lalu.
    var dateKey: String
    var checkInAt: Date?
    var checkOutAt: Date?
    var shiftName: String?
    var updatedAt: Date

    var hasCheckedIn: Bool { checkInAt != nil }
    var hasCheckedOut: Bool { checkOutAt != nil }
}

enum AttendanceWidgetRoute: String, Codable, Hashable {
    case attendance
    case clockIn
    case clockOut
}

enum AttendanceWidgetStore {
    /// Harus sama dengan App Group di entitlements kedua target.
    static let appGroupID = "group.app.aglift.hris.shared"
    static let widgetKind = "AttendanceStatusWidget"

    private static let storageKey = "attendance.snapshot.v1"
    private static let pendingRouteKey = "attendance.pending-route.v1"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    static func dateKey(for date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func save(_ snapshot: AttendanceWidgetSnapshot) {
        guard let defaults, let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: storageKey)
        WidgetCenter.shared.reloadTimelines(ofKind: widgetKind)
    }

    static func clear() {
        defaults?.removeObject(forKey: storageKey)
        WidgetCenter.shared.reloadTimelines(ofKind: widgetKind)
    }

    static func load() -> AttendanceWidgetSnapshot? {
        guard
            let defaults,
            let data = defaults.data(forKey: storageKey),
            let snapshot = try? JSONDecoder().decode(AttendanceWidgetSnapshot.self, from: data)
        else { return nil }

        // Ringkasan hari lalu tidak ditampilkan sebagai status hari ini.
        return snapshot.dateKey == dateKey() ? snapshot : nil
    }

    static func requestRoute(_ route: AttendanceWidgetRoute, at date: Date = Date()) {
        defaults?.set([route.rawValue, String(date.timeIntervalSince1970)], forKey: pendingRouteKey)
    }

    static func consumePendingRoute(maxAge: TimeInterval = 120, now: Date = Date()) -> AttendanceWidgetRoute? {
        guard
            let defaults,
            let parts = defaults.array(forKey: pendingRouteKey) as? [String],
            parts.count == 2
        else { return nil }

        defaults.removeObject(forKey: pendingRouteKey)

        guard
            let requestedAt = TimeInterval(parts[1]),
            now.timeIntervalSince1970 - requestedAt <= maxAge
        else { return nil }

        return AttendanceWidgetRoute(rawValue: parts[0])
    }
}
