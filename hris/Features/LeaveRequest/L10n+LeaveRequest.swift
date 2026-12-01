extension L10n {
    enum LeaveRequest {
        // MARK: - Titles
        static var title: String { L10n.t("Leave Request", "Pengajuan Cuti") }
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

        // MARK: - Delete
        static var deleteRequestTitle: String { L10n.t("Delete Request", "Hapus Pengajuan") }
        static var deleteConfirmMessage: String {
            L10n.t(
                "Are you sure you want to delete this leave request?",
                "Apakah Anda yakin ingin menghapus pengajuan cuti ini?"
            )
        }
        static var successTitle: String { L10n.t("Success!", "Berhasil!") }
        static var deleteSuccessMessage: String {
            L10n.t("Request deleted successfully.", "Pengajuan berhasil dihapus.")
        }
        static var deleteFailedFallback: String {
            L10n.t("Failed to delete request.", "Gagal menghapus pengajuan.")
        }

        // MARK: - Detail
        static var leaveType: String { L10n.t("Leave Type", "Jenis Cuti") }
        static var date: String { L10n.t("Date", "Tanggal") }
        static var reason: String { L10n.t("Reason", "Alasan") }
        static var duration: String { L10n.t("Duration", "Durasi") }
        static var substitute: String { L10n.t("Substitute", "Pengganti") }
        static var attachment: String { L10n.t("Attachment", "Lampiran") }
        static func daysCount(_ days: Int) -> String {
            L10n.t("\(days) Days", "\(days) Hari")
        }
        static func balanceDays(_ remaining: Int, _ allocated: Int) -> String {
            L10n.t("\(remaining) / \(allocated) Days", "\(remaining) / \(allocated) Hari")
        }

        // MARK: - Form Labels
        static var labelLeaveType: String { L10n.t("Leave Type *", "Jenis Cuti *") }
        static var labelLeaveDate: String { L10n.t("Leave Date *", "Tanggal Cuti *") }
        static var labelSubstitute: String { L10n.t("Substitute *", "Pengganti *") }
        static var labelNotesReason: String { L10n.t("Notes / Reason *", "Catatan / Alasan *") }
        static var startDate: String { L10n.t("Start Date", "Tanggal Mulai") }
        static var endDate: String { L10n.t("End Date", "Tanggal Selesai") }
        static var selectDatePlaceholder: String { L10n.t("Select", "Pilih") }
        static var sendRequest: String { L10n.t("Send Request", "Kirim Pengajuan") }

        // MARK: - Form Fields
        static var loadingLeaveTypes: String { L10n.t("Loading leave types...", "Memuat jenis cuti...") }
        static var selectLeaveTypePlaceholder: String {
            L10n.t("-- Select Leave Type --", "-- Pilih Jenis Cuti --")
        }
        static var selectSubstitute: String { L10n.t("Select Substitute", "Pilih Pengganti") }
        static var noFileChosen: String { L10n.t("No file chosen", "Belum ada file dipilih") }
        static var attachmentHint: String {
            L10n.t("PDF, JPG, PNG (Max 2MB)", "PDF, JPG, PNG (Maks 2MB)")
        }
        static var attachmentHintRequired: String {
            L10n.t("Required — PDF, JPG, PNG (Max 2MB)", "Wajib — PDF, JPG, PNG (Maks 2MB)")
        }
        static var reasonPlaceholder: String {
            L10n.t("Explain reason for your leave...", "Jelaskan alasan cuti Anda...")
        }

        // MARK: - Leave Type Info
        static func advanceNotice(_ days: Int, _ isWorking: Bool) -> String {
            isWorking
                ? L10n.t(
                    "Min. \(days) working days advance notice",
                    "Pemberitahuan min. \(days) hari kerja sebelumnya"
                )
                : L10n.t(
                    "Min. \(days) calendar days advance notice",
                    "Pemberitahuan min. \(days) hari kalender sebelumnya"
                )
        }
        static func maxDaysPerRequest(_ days: Int, _ isWorking: Bool) -> String {
            isWorking
                ? L10n.t(
                    "Max \(days) working days per request",
                    "Maks \(days) hari kerja per pengajuan"
                )
                : L10n.t(
                    "Max \(days) calendar days per request",
                    "Maks \(days) hari kalender per pengajuan"
                )
        }
        static func validBeforeShort(_ days: Int) -> String {
            L10n.t("\(days)d before", "\(days)h sebelum")
        }
        static func validAfterShort(_ days: Int) -> String {
            L10n.t("\(days)d after", "\(days)h sesudah")
        }
        static func validEventDate(_ range: String) -> String {
            L10n.t("Valid \(range) event date", "Berlaku \(range) tanggal acara")
        }
        static var attachmentRequiredInfo: String { L10n.t("Attachment required", "Lampiran wajib") }

        // MARK: - Leave Type Picker
        static var selectLeaveTypeTitle: String { L10n.t("Select Leave Type", "Pilih Jenis Cuti") }
        static var noLeaveTypeFound: String { L10n.t("No leave type found", "Jenis cuti tidak ditemukan") }
        static func quotaDays(_ days: Int) -> String {
            L10n.t("Quota \(days) days", "Kuota \(days) hari")
        }
        static func maxDaysShort(_ days: Int, _ isWorking: Bool) -> String {
            isWorking
                ? L10n.t("Max \(days) working days", "Maks \(days) hari kerja")
                : L10n.t("Max \(days) days", "Maks \(days) hari")
        }

        // MARK: - Substitute Picker
        static var searchByName: String { L10n.t("Search by name...", "Cari berdasarkan nama...") }
        static var noSubstituteFound: String { L10n.t("No substitute found", "Pengganti tidak ditemukan") }

        // MARK: - Attachment Source
        static var selectSource: String { L10n.t("Select Source", "Pilih Sumber") }
        static var sourceCamera: String { L10n.t("Camera", "Kamera") }
        static var sourceGallery: String { L10n.t("Gallery", "Galeri") }
        static func fileSelected(_ name: String) -> String {
            L10n.t("File selected: \(name)", "File dipilih: \(name)")
        }

        // MARK: - Validation & Feedback
        static var validationLeaveTypeFirst: String {
            L10n.t("Please select Leave Type first", "Mohon pilih Jenis Cuti terlebih dahulu")
        }
        static var validationLeaveType: String {
            L10n.t("Please select Leave Type", "Mohon pilih Jenis Cuti")
        }
        static var validationStartDate: String {
            L10n.t("Please select Start Date", "Mohon pilih Tanggal Mulai")
        }
        static var validationEndDate: String {
            L10n.t("Please select End Date", "Mohon pilih Tanggal Selesai")
        }
        static var validationSubstitute: String {
            L10n.t("Please select Substitute", "Mohon pilih Pengganti")
        }
        static var validationAttachment: String {
            L10n.t(
                "Attachment is required for this leave type",
                "Lampiran wajib untuk jenis cuti ini"
            )
        }
        static var validationReason: String { L10n.t("Please fill in reason", "Mohon isi alasan") }
        static func workingDays(_ days: Int) -> String {
            days == 1 ? L10n.t("1 working day", "1 hari kerja") : L10n.t("\(days) working days", "\(days) hari kerja")
        }
        static var offDaysExcluded: String {
            L10n.t("Weekends and holidays are not counted", "Akhir pekan dan hari libur tidak dihitung")
        }
        static func balanceAfter(_ remaining: Int, _ after: Int) -> String {
            L10n.t("Balance \(remaining) days · after this request \(after) days", "Sisa jatah \(remaining) hari · setelah pengajuan \(after) hari")
        }
        static var previewCalculating: String { L10n.t("Calculating working days…", "Menghitung hari kerja…") }
        static func maxDaysForType(_ days: Int, _ typeName: String, _ isWorking: Bool) -> String {
            isWorking
                ? L10n.t(
                    "Maximum \(days) working days for \(typeName)",
                    "Maksimal \(days) hari kerja untuk \(typeName)"
                )
                : L10n.t(
                    "Maximum \(days) calendar days for \(typeName)",
                    "Maksimal \(days) hari kalender untuk \(typeName)"
                )
        }
        static var submitSuccessMessage: String {
            L10n.t(
                "Your leave request has been submitted successfully.",
                "Pengajuan cuti Anda berhasil diajukan."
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
