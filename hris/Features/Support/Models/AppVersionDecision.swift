import Foundation

struct AppVersionDecision {
    let forceUpdate: Bool
    let softUpdate: Bool
    let currentVersion: String
    let payload: AppVersionPayload?

    static let none = AppVersionDecision(
        forceUpdate: false,
        softUpdate: false,
        currentVersion: "",
        payload: nil
    )
}
