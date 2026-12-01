extension L10n {
    enum VisitAttendance {
        // MARK: - Titles
        static var title: String { L10n.t("Visit Schedule", "Jadwal Kunjungan") }
        static var formTitle: String { L10n.t("Visit", "Kunjungan") }
        static var detailTitle: String { L10n.t("Visit Detail", "Detail Kunjungan") }

        // MARK: - List / Filters
        static var filterAll: String { L10n.t("All", "Semua") }
        static var filterActive: String { L10n.t("Active", "Aktif") }
        static var filterApproved: String { L10n.t("Approved", "Disetujui") }
        static var filterRejected: String { L10n.t("Rejected", "Ditolak") }
        static var noMoreVisits: String { L10n.t("No more visits", "Tidak ada kunjungan lagi") }
        static var emptyTitle: String { L10n.t("No Visits Found", "Kunjungan Tidak Ditemukan") }
        static var emptyMessage: String {
            L10n.t("Try changing filters or add a new visit.", "Coba ubah filter atau tambahkan kunjungan baru.")
        }
        static var statusUnknown: String { L10n.t("Unknown", "Tidak Diketahui") }
        static var statusPending: String { L10n.t("Pending", "Menunggu") }

        // MARK: - Card / Detail
        static var site: String { L10n.t("Site Name", "Nama Lokasi") }
        static var siteAddress: String { L10n.t("Site Address", "Alamat Lokasi") }
        static var reason: String { L10n.t("Reason", "Alasan") }
        static func reasonLine(_ reason: String) -> String {
            L10n.t("Reason: \(reason)", "Alasan: \(reason)")
        }
        static var checkIn: String { L10n.t("Check In", "Absen Masuk") }
        static var checkOut: String { L10n.t("Check Out", "Absen Pulang") }
        static var attachments: String { L10n.t("Attachments", "Lampiran") }
        static var attachmentIn: String { L10n.t("Check In Attachment", "Lampiran Absen Masuk") }
        static var attachmentOut: String { L10n.t("Check Out Attachment", "Lampiran Absen Pulang") }
        static var viewAttachment: String { L10n.t("View attachment", "Lihat lampiran") }

        // MARK: - Delete
        static var deleteVisitTitle: String { L10n.t("Delete Visit", "Hapus Kunjungan") }
        static var deleteConfirmMessage: String {
            L10n.t(
                "Are you sure you want to delete this visit?",
                "Apakah Anda yakin ingin menghapus kunjungan ini?"
            )
        }
        static var successTitle: String { L10n.t("Success!", "Berhasil!") }
        static var deleteSuccessMessage: String {
            L10n.t("Visit deleted successfully.", "Kunjungan berhasil dihapus.")
        }
        static var deleteFailedFallback: String {
            L10n.t("Failed to delete visit.", "Gagal menghapus kunjungan.")
        }

        // MARK: - Form
        static var labelRequestDate: String { L10n.t("Request Date *", "Tanggal Pengajuan *") }
        static var requestDate: String { L10n.t("Request Date", "Tanggal Pengajuan") }
        static var selectDate: String { L10n.t("Select request date", "Pilih tanggal pengajuan") }
        static var labelSite: String { L10n.t("Site Location *", "Lokasi Kunjungan *") }
        static var selectSite: String { L10n.t("Select Site Location", "Pilih Lokasi Kunjungan") }
        static var loadingSites: String { L10n.t("Loading sites...", "Memuat lokasi...") }
        static var searchSite: String { L10n.t("Search site...", "Cari lokasi...") }
        static var noSiteFound: String { L10n.t("No site found", "Lokasi tidak ditemukan") }
        static var includeCheckIn: String { L10n.t("Include Check In", "Sertakan Absen Masuk") }
        static var includeCheckOut: String { L10n.t("Include Check Out", "Sertakan Absen Pulang") }
        static var checkInTime: String { L10n.t("Check In Time", "Waktu Absen Masuk") }
        static var checkOutTime: String { L10n.t("Check Out Time", "Waktu Absen Pulang") }
        static var selectTime: String { L10n.t("Select Time", "Pilih Waktu") }
        static var attachProof: String { L10n.t("Attach Proof", "Lampirkan Bukti") }
        static var noFileChosen: String { L10n.t("No file chosen", "Belum ada file dipilih") }
        static var labelReason: String { L10n.t("Reason *", "Alasan *") }
        static var reasonPlaceholder: String {
            L10n.t("Explain the reason for this request...", "Jelaskan alasan pengajuan ini...")
        }
        static var sendRequest: String { L10n.t("Send Request", "Kirim Pengajuan") }

        // MARK: - Attachment Source
        static var selectSource: String { L10n.t("Select Source", "Pilih Sumber") }
        static var sourceCamera: String { L10n.t("Camera", "Kamera") }
        static var sourceGallery: String { L10n.t("Gallery", "Galeri") }

        // MARK: - Validation & Feedback
        static var validationSite: String {
            L10n.t("Please select Site Location", "Mohon pilih Lokasi Kunjungan")
        }
        static var validationRequestDate: String {
            L10n.t("Please select Request Date", "Mohon pilih Tanggal Pengajuan")
        }
        static var validationIncludeOne: String {
            L10n.t(
                "Please include at least Check In or Check Out",
                "Mohon sertakan minimal Absen Masuk atau Absen Pulang"
            )
        }
        static var validationCheckInTime: String {
            L10n.t("Please select Check In time", "Mohon pilih waktu Absen Masuk")
        }
        static var validationCheckOutTime: String {
            L10n.t("Please select Check Out time", "Mohon pilih waktu Absen Pulang")
        }
        static var validationReason: String { L10n.t("Please fill in the reason", "Mohon isi alasan") }
        static var submitSuccessMessage: String {
            L10n.t(
                "Your visit attendance has been submitted successfully.",
                "Pengajuan kunjungan Anda berhasil diajukan."
            )
        }
        static var submitFailedFallback: String {
            L10n.t("Failed to submit request", "Gagal mengirim pengajuan")
        }
        static func unexpectedError(_ detail: String) -> String {
            L10n.t("An unexpected error occurred: \(detail)", "Terjadi kesalahan tak terduga: \(detail)")
        }
    }
}
