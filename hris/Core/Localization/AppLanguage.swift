import Foundation

/// Bahasa yang didukung aplikasi: Indonesia (id) dan Inggris (en).
enum AppLanguage: String, CaseIterable {
    case id
    case en

    var displayName: String {
        switch self {
        case .id: return "Bahasa Indonesia"
        case .en: return "English"
        }
    }

    /// Default mengikuti bahasa perangkat; selain Inggris jatuh ke Indonesia.
    static var deviceDefault: AppLanguage {
        Locale.preferredLanguages.first?.hasPrefix("en") == true ? .en : .id
    }
}
