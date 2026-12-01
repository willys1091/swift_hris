import SwiftUI

enum AppAppearance: String, CaseIterable {
    case system
    case light
    case dark

    static let storageKey = "app_appearance"

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    var icon: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max.fill"
        case .dark: "moon.fill"
        }
    }

    var label: String {
        switch self {
        case .system: L10n.Account.appearanceSystem
        case .light: L10n.Account.appearanceLight
        case .dark: L10n.Account.appearanceDark
        }
    }
}
