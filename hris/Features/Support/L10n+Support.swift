import Foundation

extension L10n {
    enum Support {
        // MARK: Update Required screen
        static var updateRequiredTitle: String {
            L10n.t("Update Required", "Pembaruan Diperlukan")
        }
        static var updateOutdatedNotes: String {
            L10n.t(
                "This version of the app is no longer supported. Please update to the latest version to continue.",
                "Versi aplikasi ini sudah tidak didukung. Silakan perbarui ke versi terbaru untuk melanjutkan."
            )
        }
        static func versionInfo(_ current: String, _ latest: String) -> String {
            L10n.t(
                "Your version: \(current)  •  Latest: \(latest)",
                "Versi Anda: \(current)  •  Terbaru: \(latest)"
            )
        }
        static var updateNow: String {
            L10n.t("Update Now", "Perbarui Sekarang")
        }
        static var exitApp: String {
            L10n.t("Exit App", "Keluar dari Aplikasi")
        }
        static var cannotOpenUpdatePage: String {
            L10n.t("Unable to open the update page.", "Tidak dapat membuka halaman pembaruan.")
        }

        // MARK: Error fallbacks
        static func unexpectedError(_ detail: String) -> String {
            L10n.t(
                "An unexpected error occurred: \(detail)",
                "Terjadi kesalahan tak terduga: \(detail)"
            )
        }
        static func errorWithDetail(_ detail: String) -> String {
            L10n.t("Error: \(detail)", "Kesalahan: \(detail)")
        }
    }
}
