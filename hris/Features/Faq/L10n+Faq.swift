import Foundation

extension L10n {
    enum Faq {
        static var loadFailed: String { L10n.t("Failed to load FAQ.", "Gagal memuat FAQ.") }
        static var emptyState: String { L10n.t("No questions found", "Pertanyaan tidak ditemukan") }
    }
}
