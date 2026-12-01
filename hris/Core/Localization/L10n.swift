/// Teks UI dua bahasa (en/id). String didefinisikan per fitur di file
/// L10n+<Fitur>.swift sebagai `enum <Fitur>` di dalam extension L10n;
/// string lintas-fitur ada di L10n.Common.
enum L10n {
    static func t(_ en: String, _ id: String) -> String {
        LanguageManager.shared.language == .id ? id : en
    }

    /// Untuk DateFormatter.locale agar nama hari/bulan ikut bahasa aktif.
    static var localeIdentifier: String {
        LanguageManager.shared.language == .id ? "id_ID" : "en_US"
    }

    enum Common {
        static var yes: String { L10n.t("Yes", "Ya") }
        static var no: String { L10n.t("No", "Tidak") }
        static var cancel: String { L10n.t("Cancel", "Batal") }
        static var ok: String { L10n.t("OK", "OK") }
        static var save: String { L10n.t("Save", "Simpan") }
        static var close: String { L10n.t("Close", "Tutup") }
        static var retry: String { L10n.t("Retry", "Coba Lagi") }
        static var submit: String { L10n.t("Submit", "Kirim") }
        static var fixHighlightedFields: String {
            L10n.t("Please complete the highlighted fields", "Lengkapi kolom yang ditandai merah")
        }
        static var search: String { L10n.t("Search", "Cari") }
        static var loading: String { L10n.t("Loading...", "Memuat...") }
        static var noRecords: String { L10n.t("No records", "Tidak ada data") }
        static var seeAll: String { L10n.t("See All", "Lihat Semua") }
        static var error: String { L10n.t("Error", "Kesalahan") }
        static var success: String { L10n.t("Success", "Berhasil") }
        static var delete: String { L10n.t("Delete", "Hapus") }
        static var confirm: String { L10n.t("Confirm", "Konfirmasi") }
        static var back: String { L10n.t("Back", "Kembali") }
        static var next: String { L10n.t("Next", "Lanjut") }
        static var done: String { L10n.t("Done", "Selesai") }
        static var showMore: String { L10n.t("Show more", "Selengkapnya") }
        static var showLess: String { L10n.t("Show less", "Ringkas") }

        static var greetingMorning: String { L10n.t("Good Morning", "Selamat Pagi") }
        static var greetingAfternoon: String { L10n.t("Good Afternoon", "Selamat Siang") }
        static var greetingEvening: String { L10n.t("Good Evening", "Selamat Sore") }
        static var greetingNight: String { L10n.t("Good Evening", "Selamat Malam") }
    }
}
