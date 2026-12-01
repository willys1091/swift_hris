extension L10n {
    enum Approval {
        // MARK: - Titles
        static var listTitle: String { L10n.t("Approval List", "Daftar Persetujuan") }
        static var detailTitle: String { L10n.t("Approval Detail", "Detail Persetujuan") }
        static var responseTitle: String { L10n.t("Response", "Tanggapan") }

        // MARK: - Filters
        static var filterAll: String { L10n.t("All", "Semua") }
        static var filterAttendanceRequest: String { L10n.t("Attendance Request", "Pengajuan Absensi") }
        static var filterLeaveRequest: String { L10n.t("Leave Request", "Pengajuan Cuti") }
        static var filterClaimMobile: String { L10n.t("Claim Mobile", "Klaim Mobile") }
        static var filterVisitAttendance: String { L10n.t("Visit Attendance", "Kunjungan") }

        /// Label tampilan untuk kunci filter internal / nama modul terformat
        /// (kunci tetap bahasa Inggris; nilai tak dikenal dikembalikan apa adanya).
        static func filterLabel(_ key: String) -> String {
            switch key {
            case "All": filterAll
            case "Attendance Request": filterAttendanceRequest
            case "Leave Request": filterLeaveRequest
            case "Claim Mobile": filterClaimMobile
            case "Visit Attendance": filterVisitAttendance
            default: key
            }
        }

        // MARK: - List
        static var emptyTitle: String { L10n.t("No Approvals Found", "Tidak Ada Persetujuan Ditemukan") }
        static var emptyMessage: String {
            L10n.t("Requests waiting for your approval will appear here.", "Pengajuan yang menunggu persetujuan Anda akan muncul di sini.")
        }

        // MARK: - Status
        static var statusPending: String { L10n.t("Pending", "Menunggu") }
        static var statusProcessed: String { L10n.t("Processed", "Diproses") }

        /// Label tampilan untuk status internal ("Pending"/"Processed").
        static func statusLabel(_ status: String) -> String {
            switch status.lowercased() {
            case "pending": statusPending
            case "processed": statusProcessed
            default: status
            }
        }

        // MARK: - Actions
        static var approve: String { L10n.t("Approve", "Setujui") }
        static var reject: String { L10n.t("Reject", "Tolak") }

        /// Label tampilan untuk tipe aksi internal ("Approve"/"Reject").
        static func actionLabel(_ type: String) -> String {
            switch type {
            case "Approve": approve
            case "Reject": reject
            default: type
            }
        }

        // MARK: - Card Info Rows
        static var checkInOut: String { L10n.t("Check In - Check Out", "Absen Masuk - Absen Pulang") }
        static var reason: String { L10n.t("Reason", "Alasan") }
        static var number: String { L10n.t("Number", "Nomor") }
        static var nominal: String { L10n.t("Amount", "Nominal") }
        static var leaveType: String { L10n.t("Leave Type", "Jenis Cuti") }
        static var site: String { L10n.t("Site", "Lokasi") }
        static var period: String { L10n.t("Period", "Periode") }
        static var totalDays: String { L10n.t("Total Days", "Jumlah Hari") }
        static func daysCount(_ days: String) -> String {
            L10n.t("\(days) day(s)", "\(days) hari")
        }

        // MARK: - Detail
        static var requestDetails: String { L10n.t("Request Details", "Detail Pengajuan") }
        static var requester: String { L10n.t("Requester", "Pemohon") }
        static var unknown: String { L10n.t("Unknown", "Tidak Diketahui") }
        static func moduleLabel(_ name: String) -> String {
            L10n.t("Module: \(name)", "Modul: \(name)")
        }
        static func headerIdLabel(_ id: String) -> String {
            L10n.t("Header ID: \(id)", "ID Header: \(id)")
        }
        static var submittedAt: String { L10n.t("Submitted", "Tanggal Pengajuan") }
        static var checkIn: String { L10n.t("Check In", "Absen Masuk") }
        static var checkOut: String { L10n.t("Check Out", "Absen Pulang") }
        static var substitute: String { L10n.t("Substitute", "Pengganti") }
        static var phoneNumber: String { L10n.t("Phone Number", "Nomor HP") }
        static var purchaseDate: String { L10n.t("Purchase Date", "Tanggal Pembelian") }
        static var remarks: String { L10n.t("Remarks", "Catatan") }
        static var loanType: String { L10n.t("Loan Type", "Jenis Pinjaman") }
        static var tenor: String { L10n.t("Tenor", "Tenor") }
        static var purpose: String { L10n.t("Purpose", "Tujuan") }
        static var requestDate: String { L10n.t("Request Date", "Tanggal Permintaan") }
        static var noDetail: String { L10n.t("No additional details", "Tidak ada detail tambahan") }
        static func monthCount(_ months: String) -> String {
            L10n.t("\(months) month(s)", "\(months) bulan")
        }

        // MARK: - Attachments
        static var attachments: String { L10n.t("Attachments", "Lampiran") }
        static var attachment: String { L10n.t("Attachment", "Lampiran") }
        static var attachmentIn: String { L10n.t("Check In Attachment", "Lampiran Absen Masuk") }
        static var attachmentOut: String { L10n.t("Check Out Attachment", "Lampiran Absen Pulang") }

        // MARK: - Response
        static var addNoteLabel: String { L10n.t("Add a note *", "Tambahkan catatan *") }
        static var confirmApprove: String {
            L10n.t("Confirm Approval", "Konfirmasi Persetujuan")
        }
        static var confirmReject: String {
            L10n.t("Confirm Rejection", "Konfirmasi Penolakan")
        }
        static func actionRequestTitle(_ action: String) -> String {
            L10n.t("\(action) Request", "\(action) Pengajuan")
        }
        static var noTitle: String { L10n.t("No Title", "Tanpa Judul") }
        static func byRequester(_ name: String) -> String {
            L10n.t("by \(name)", "oleh \(name)")
        }
        static var reasonPlaceholder: String {
            L10n.t("Please describe your reason...", "Mohon jelaskan alasan Anda...")
        }
        static var rejectionReasonRequired: String {
            L10n.t("Please enter a reason for rejection", "Mohon isi alasan penolakan")
        }
        static var approveSuccessMessage: String {
            L10n.t("Request approved successfully", "Pengajuan berhasil disetujui")
        }
        static var rejectSuccessMessage: String {
            L10n.t("Request rejected successfully", "Pengajuan berhasil ditolak")
        }

        // MARK: - Errors
        static func unexpectedError(_ detail: String) -> String {
            L10n.t("An unexpected error occurred: \(detail)", "Terjadi kesalahan tak terduga: \(detail)")
        }
    }
}
