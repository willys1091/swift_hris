import Foundation

struct AppVersionPayload: Decodable {
    /// Versi minimum/terbaru yang berlaku untuk iOS: field per-platform
    /// (min_version_ios / latest_version_ios) diutamakan; backend lama yang
    /// belum mengirimnya jatuh ke min_version / latest_version bersama.
    let minVersion: String
    let latestVersion: String
    let androidUrl: String
    let iosUrl: String
    let notes: String

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        let sharedMin = container.flexString("min_version") ?? "0.0.0"
        let sharedLatest = container.flexString("latest_version") ?? "0.0.0"
        minVersion = Self.nonEmpty(container.flexString("min_version_ios")) ?? sharedMin
        latestVersion = Self.nonEmpty(container.flexString("latest_version_ios")) ?? sharedLatest
        androidUrl = container.flexString("android_url") ?? ""
        iosUrl = container.flexString("ios_url") ?? ""
        notes = container.flexString("notes") ?? ""
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value, !value.isEmpty else { return nil }
        return value
    }
}
