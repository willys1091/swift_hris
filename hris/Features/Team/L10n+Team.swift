import Foundation

extension L10n {
    enum Team {
        static var title: String { L10n.t("Team", "Tim") }
        static var searchPlaceholder: String {
            L10n.t("Search name, position, department", "Cari nama, jabatan, departemen")
        }
        static var a11yClearSearch: String { L10n.t("Clear search", "Hapus pencarian") }

        static var onLeave: String { L10n.t("On leave", "Cuti") }
        static func pillLeaveUntil(_ date: String) -> String {
            L10n.t("Leave until \(date)", "Cuti s/d \(date)")
        }
        static var onLeaveToday: String { L10n.t("On leave today", "Cuti hari ini") }
        static var a11yBirthdayToday: String { L10n.t(", birthday today", ", ulang tahun hari ini") }

        static var emptySearchTitle: String { L10n.t("No colleagues found", "Rekan kerja tidak ditemukan") }
        static var emptySearchHint: String {
            L10n.t("Try another name, position or department.", "Coba nama, jabatan, atau departemen lain.")
        }
        static var emptyAllTitle: String { L10n.t("No colleagues yet", "Belum ada rekan kerja") }
        static var emptyAllHint: String {
            L10n.t("Your colleagues will appear here.", "Rekan kerja Anda akan tampil di sini.")
        }
        static func unexpectedError(_ message: String) -> String {
            L10n.t("An unexpected error occurred: \(message)", "Terjadi kesalahan tak terduga: \(message)")
        }

        static var actionCall: String { L10n.t("Call", "Telepon") }
        static var actionWhatsApp: String { L10n.t("WhatsApp", "WhatsApp") }
        static var actionEmail: String { L10n.t("Email", "Email") }
        static var noContact: String { L10n.t("No contact details yet", "Kontak belum tersedia") }
        static var openFailed: String { L10n.t("Couldn't open the app", "Tidak bisa membuka aplikasi") }

        static var rowToday: String { L10n.t("Today", "Status hari ini") }
        static var rowBirthday: String { L10n.t("Birthday", "Ulang tahun") }
        static var rowPhone: String { L10n.t("Phone", "Telepon") }
        static var rowEmail: String { L10n.t("Email", "Email") }

        static func statusLeaveUntil(_ date: String) -> String {
            L10n.t("On leave until \(date)", "Cuti sampai \(date)")
        }
        static var birthdayTodayValue: String { L10n.t("Today \u{1F382}", "Hari ini \u{1F382}") }
    }
}
