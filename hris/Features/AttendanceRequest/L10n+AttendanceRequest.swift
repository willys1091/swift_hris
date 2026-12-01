extension L10n {
    enum AttendanceRequest {
        // MARK: - Titles
        static var title: String { L10n.t("Attendance Request", "Pengajuan Absensi") }
        static var detailTitle: String { L10n.t("Request Detail", "Detail Pengajuan") }

        // MARK: - List / Filters
        static var filterAll: String { L10n.t("All", "Semua") }
        static var filterActive: String { L10n.t("Active", "Aktif") }
        static var filterApproved: String { L10n.t("Approved", "Disetujui") }
        static var filterRejected: String { L10n.t("Rejected", "Ditolak") }
        static var noMoreRequests: String { L10n.t("No more requests", "Tidak ada pengajuan lagi") }
        static var emptyTitle: String { L10n.t("No Requests Found", "Pengajuan Tidak Ditemukan") }
        static var emptyMessage: String {
            L10n.t("Try changing filters or add a new request.", "Coba ubah filter atau tambahkan pengajuan baru.")
        }
        static var statusUnknown: String { L10n.t("Unknown", "Tidak Diketahui") }
        static var statusPending: String { L10n.t("Pending", "Menunggu") }

        // MARK: - Card / Detail
        static var reason: String { L10n.t("Reason", "Alasan") }
        static func reasonLine(_ reason: String) -> String {
            L10n.t("Reason: \(reason)", "Alasan: \(reason)")
        }
        static var checkIn: String { L10n.t("Check In", "Absen Masuk") }
        static var checkOut: String { L10n.t("Check Out", "Absen Pulang") }

        // MARK: - Delete
        static var deleteRequestTitle: String { L10n.t("Delete Request", "Hapus Pengajuan") }
        static var deleteConfirmMessage: String {
            L10n.t(
                "Are you sure you want to delete this request?",
                "Apakah Anda yakin ingin menghapus pengajuan ini?"
            )
        }
        static var successTitle: String { L10n.t("Success!", "Berhasil!") }
        static var deleteSuccessMessage: String {
            L10n.t("Request deleted successfully.", "Pengajuan berhasil dihapus.")
        }
        static var deleteFailedFallback: String {
            L10n.t("Failed to delete request.", "Gagal menghapus pengajuan.")
        }

        // MARK: - Form
        static var labelRequestDate: String { L10n.t("Request Date *", "Tanggal Pengajuan *") }
        static var requestDate: String { L10n.t("Request Date", "Tanggal Pengajuan") }
        static var selectDate: String { L10n.t("Select Date", "Pilih Tanggal") }
        static var includeCheckIn: String { L10n.t("Include Check In", "Sertakan Absen Masuk") }
        static var includeCheckOut: String { L10n.t("Include Check Out", "Sertakan Absen Pulang") }
        static var checkInTime: String { L10n.t("Check In Time", "Waktu Absen Masuk") }
        static var checkOutTime: String { L10n.t("Check Out Time", "Waktu Absen Pulang") }
        static var selectTime: String { L10n.t("Select Time", "Pilih Waktu") }
        static var attachProofOptional: String {
            L10n.t("Attach Proof (Optional)", "Lampirkan Bukti (Opsional)")
        }
        static var noFileChosen: String { L10n.t("No file chosen", "Belum ada file dipilih") }
        static var labelReason: String { L10n.t("Reason *", "Alasan *") }
        static var reasonPlaceholder: String {
            L10n.t("Describe reason...", "Jelaskan alasan Anda...")
        }
        static var sendRequest: String { L10n.t("Send Request", "Kirim Pengajuan") }

        // MARK: - Attachment Source
        static var selectSource: String { L10n.t("Select Source", "Pilih Sumber") }
        static var sourceCamera: String { L10n.t("Camera", "Kamera") }
        static var sourceGallery: String { L10n.t("Gallery", "Galeri") }

        // MARK: - Validation & Feedback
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
        static var validationReason: String { L10n.t("Please fill in reason", "Mohon isi alasan") }
        static var submitSuccessMessage: String {
            L10n.t(
                "Your attendance request has been submitted successfully.",
                "Pengajuan absensi Anda berhasil diajukan."
            )
        }
        static var submitFailedFallback: String {
            L10n.t("Failed to submit data", "Gagal mengirim data")
        }
        static func unexpectedError(_ detail: String) -> String {
            L10n.t("An unexpected error occurred: \(detail)", "Terjadi kesalahan tak terduga: \(detail)")
        }
    }
}
