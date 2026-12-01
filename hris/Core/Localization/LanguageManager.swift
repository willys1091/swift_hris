import Foundation
import Observation

/// Menyimpan bahasa aktif dan mempersistkannya ke UserDefaults.
/// View yang membaca L10n di body otomatis ter-render ulang saat bahasa
/// berganti karena akses `language` terlacak oleh Observation.
@Observable
final class LanguageManager {
    static let shared = LanguageManager()

    private static let storageKey = "app_language"

    var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: Self.storageKey)
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: Self.storageKey)
        language = saved.flatMap(AppLanguage.init(rawValue:)) ?? .deviceDefault
    }
}
