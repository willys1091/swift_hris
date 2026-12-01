import Foundation

extension L10n {
    enum News {
        static var title: String { L10n.t("Company News", "Berita Perusahaan") }
        static var detailTitle: String { L10n.t("News Detail", "Detail Berita") }
        static var noMoreNews: String { L10n.t("No more news", "Tidak ada berita lagi") }
        static var emptyState: String { L10n.t("No news found.", "Berita tidak ditemukan.") }
        static var noTitle: String { L10n.t("No Title", "Tanpa Judul") }
        static var noContent: String { L10n.t("No content available.", "Konten tidak tersedia.") }
        static var readMore: String { L10n.t("Read More", "Baca Selengkapnya") }

        static func unexpectedError(_ message: String) -> String {
            L10n.t("An unexpected error occurred: \(message)", "Terjadi kesalahan tak terduga: \(message)")
        }

        static var filterAll: String { L10n.t("All", "Semua") }
        static var typeNews: String { L10n.t("News", "Berita") }
        static var typeInformation: String { L10n.t("Information", "Informasi") }
    }
}
