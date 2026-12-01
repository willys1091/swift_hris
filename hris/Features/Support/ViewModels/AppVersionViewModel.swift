import Foundation
import Observation

@MainActor
@Observable
final class AppVersionViewModel {
    private let api: ApiService
    private let storage: StorageService

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func check() async -> AppVersionDecision {
        guard let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
              !current.isEmpty else {
            return .none
        }

        do {
            let data = try await api.get("/app-version")
            let response = try api.decode(AppVersionResponse.self, from: data)
            guard let payload = response.payload else { return .none }

            let storeUrl = payload.iosUrl
            if storeUrl.isEmpty { return .none }

            let mustUpdate = Self.isLower(current, payload.minVersion)
            let hasNewer = Self.isLower(current, payload.latestVersion)

            return AppVersionDecision(
                forceUpdate: mustUpdate,
                softUpdate: !mustUpdate && hasNewer,
                currentVersion: current,
                payload: payload
            )
        } catch {
            return .none
        }
    }

    static func isLower(_ a: String, _ b: String) -> Bool {
        let pa = parseVersion(a)
        let pb = parseVersion(b)
        let len = max(pa.count, pb.count)
        for i in 0..<len {
            let x = i < pa.count ? pa[i] : 0
            let y = i < pb.count ? pb[i] : 0
            if x != y { return x < y }
        }
        return false
    }

    private static func parseVersion(_ v: String) -> [Int] {
        let clean = v.split(separator: "+").first.map(String.init)?
            .trimmingCharacters(in: .whitespaces) ?? ""
        return clean.split(separator: ".").map { segment in
            Int(segment.filter(\.isNumber)) ?? 0
        }
    }
}
