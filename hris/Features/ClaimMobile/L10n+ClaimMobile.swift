extension L10n {
    enum ClaimMobile {
        // MARK: - Titles
        static var title: String { L10n.t("Mobile Claim", "Klaim Mobile") }
        static var detailTitle: String { L10n.t("Claim Detail", "Detail Klaim") }

        // MARK: - Detail
        static var claimAmount: String { L10n.t("Claim Amount", "Nominal Klaim") }
        static var remarks: String { L10n.t("Remarks", "Keterangan") }
        static var phoneNumber: String { L10n.t("Phone Number", "Nomor Telepon") }
        static var period: String { L10n.t("Period", "Periode") }
        static var statusUnknown: String { L10n.t("Unknown", "Tidak Diketahui") }

        // MARK: - List / Filters
        static var filterAll: String { L10n.t("All", "Semua") }
        static var filterActive: String { L10n.t("Active", "Aktif") }
        static var filterApproved: String { L10n.t("Approved", "Disetujui") }
        static var filterRejected: String { L10n.t("Rejected", "Ditolak") }
        static var noMoreClaims: String { L10n.t("No more claims", "Tidak ada klaim lagi") }
        static var emptyTitle: String { L10n.t("No Claims Found", "Klaim Tidak Ditemukan") }
        static var emptyMessage: String { L10n.t("Try changing filters or add a new claim.", "Coba ubah filter atau tambahkan klaim baru.") }

        // MARK: - Delete
        static var deleteClaimTitle: String { L10n.t("Delete Claim", "Hapus Klaim") }
        static var deleteConfirmMessage: String { L10n.t("Are you sure?", "Apakah Anda yakin?") }
        static var successTitle: String { L10n.t("Success!", "Berhasil!") }
        static var deleteSuccessMessage: String { L10n.t("Claim deleted successfully.", "Klaim berhasil dihapus.") }
        static var deleteFailedFallback: String { L10n.t("Failed to delete claim.", "Gagal menghapus klaim.") }

        // MARK: - Form Labels
        static var labelPhone: String { L10n.t("Phone Number *", "Nomor Telepon *") }
        static var labelPurchaseDate: String { L10n.t("Purchase Date *", "Tanggal Pembelian *") }
        static var labelPeriod: String { L10n.t("Period (Month & Year) *", "Periode (Bulan & Tahun) *") }
        static var labelAmount: String { L10n.t("Amount *", "Nominal *") }
        static var labelRemarks: String { L10n.t("Remarks", "Keterangan") }
        static var labelAttachment: String { L10n.t("Attachment *", "Lampiran *") }

        // MARK: - Form Fields
        static var phonePlaceholder: String { L10n.t("e.g. 081234567890", "cth. 081234567890") }
        static var amountPlaceholder: String { L10n.t("e.g. 500000", "cth. 500000") }
        static var remarksPlaceholder: String { L10n.t("Describe reason for this claim...", "Jelaskan alasan klaim ini...") }
        static var selectPurchaseDate: String { L10n.t("Select purchase date", "Pilih tanggal pembelian") }
        static var selectPeriod: String { L10n.t("Select Period", "Pilih Periode") }
        static var noFileChosen: String { L10n.t("No file chosen", "Belum ada file dipilih") }
        static var attachmentHint: String { L10n.t("JPG, PNG, PDF (Max 2MB)", "JPG, PNG, PDF (Maks 2MB)") }
        static var attachment: String { L10n.t("Attachment", "Lampiran") }
        static var viewAttachment: String { L10n.t("View proof of purchase", "Lihat bukti pembelian") }
        static var submitClaim: String { L10n.t("Submit Claim", "Ajukan Klaim") }

        // MARK: - Attachment Source
        static var selectSource: String { L10n.t("Select Source", "Pilih Sumber") }
        static var sourceCamera: String { L10n.t("Camera", "Kamera") }
        static var sourceGallery: String { L10n.t("Gallery", "Galeri") }
        static var sourceDocument: String { L10n.t("Document", "Dokumen") }

        // MARK: - Validation & Feedback
        static var validationPhone: String { L10n.t("Please enter Phone Number", "Mohon masukkan Nomor Telepon") }
        static var validationPurchaseDate: String { L10n.t("Please select Purchase Date", "Mohon pilih Tanggal Pembelian") }
        static var validationPeriod: String { L10n.t("Please select Period", "Mohon pilih Periode") }
        static var validationAmount: String { L10n.t("Please enter Amount", "Mohon masukkan Nominal") }
        static var validationAttachment: String { L10n.t("Please attach a file", "Mohon lampirkan file") }
        static var submitSuccessMessage: String { L10n.t("Your mobile claim has been submitted successfully.", "Klaim mobile Anda berhasil diajukan.") }
        static var submitFailedFallback: String { L10n.t("Failed to submit claim.", "Gagal mengajukan klaim.") }
        static func unexpectedError(_ detail: String) -> String {
            L10n.t("An unexpected error occurred: \(detail)", "Terjadi kesalahan tak terduga: \(detail)")
        }

        // MARK: - Period Picker
        static var monthNames: [String] {
            [
                L10n.t("January", "Januari"),
                L10n.t("February", "Februari"),
                L10n.t("March", "Maret"),
                L10n.t("April", "April"),
                L10n.t("May", "Mei"),
                L10n.t("June", "Juni"),
                L10n.t("July", "Juli"),
                L10n.t("August", "Agustus"),
                L10n.t("September", "September"),
                L10n.t("October", "Oktober"),
                L10n.t("November", "November"),
                L10n.t("December", "Desember")
            ]
        }
    }
}
