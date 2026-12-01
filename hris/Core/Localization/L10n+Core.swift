/// Teks UI lapisan Core/App (tab bar, splash, error jaringan/API,
/// validasi, status persetujuan, dan komponen bersama).
extension L10n {
    enum Core {
        // MARK: - Tab bar

        static var navHome: String { L10n.t("Home", "Beranda") }
        static var navTeam: String { L10n.t("Team", "Tim") }
        static var navApproval: String { L10n.t("Approval", "Persetujuan") }
        static var navAccount: String { L10n.t("Account", "Akun") }
        static var navCreate: String { L10n.t("New", "Buat") }
        static var newRequest: String { L10n.t("New request", "Buat pengajuan") }

        // MARK: - Splash

        static var splashTagline: String { L10n.t("HR Management System", "Sistem Manajemen SDM") }

        // MARK: - Accessibility
        //
        // Label untuk kontrol yang isinya cuma ikon. Tanpa ini VoiceOver
        // membacakan nama simbol SF-nya ("chevron.backward"), bukan fungsinya.

        static var a11yBack: String { L10n.t("Back", "Kembali") }
        static var a11yNotifications: String { L10n.t("Notifications", "Notifikasi") }
        static var a11yNotificationsUnread: String {
            L10n.t("Notifications, unread items", "Notifikasi, ada yang belum dibaca")
        }
        static var a11yShowAsList: String { L10n.t("Show as list", "Tampilkan sebagai daftar") }
        static var a11yShowAsCalendar: String { L10n.t("Show as calendar", "Tampilkan sebagai kalender") }
        static var a11yClearDateFilter: String { L10n.t("Clear date filter", "Hapus filter tanggal") }

        // MARK: - Session & connectivity

        static var sessionExpired: String {
            L10n.t("Your session has expired. Please log in again.",
                   "Sesi Anda telah berakhir. Silakan masuk kembali.")
        }
        static var offline: String {
            L10n.t("No internet connection", "Tidak ada koneksi internet")
        }
        static var backOnline: String {
            L10n.t("Internet connection restored", "Koneksi internet tersambung kembali")
        }

        // MARK: - API errors

        static var errorNoConnection: String {
            L10n.t("No internet connection. Please check your network.",
                   "Tidak ada koneksi internet. Silakan periksa jaringan Anda.")
        }
        static var errorTimeout: String {
            L10n.t("The server is taking too long to respond. Please try again.",
                   "Server terlalu lama merespons. Silakan coba lagi.")
        }
        static var errorForbidden: String {
            L10n.t("Access denied. You do not have permission.",
                   "Akses ditolak. Anda tidak memiliki izin.")
        }
        static var errorNotFound: String {
            L10n.t("Data not found.", "Data tidak ditemukan.")
        }
        static var errorServer: String {
            L10n.t("The server is experiencing issues.", "Server sedang mengalami gangguan.")
        }
        static func errorStatus(_ code: Int) -> String {
            L10n.t("Server error (\(code)).", "Kesalahan server (\(code)).")
        }
        static var errorGeneric: String {
            L10n.t("Something went wrong. Please try again.",
                   "Terjadi kesalahan. Silakan coba lagi.")
        }

        // MARK: - Location errors

        static var locationServiceDisabled: String {
            L10n.t("Location service is disabled. Please enable GPS.",
                   "Layanan lokasi tidak aktif. Silakan aktifkan GPS.")
        }
        static var locationPermissionDenied: String {
            L10n.t("Location permission denied.", "Izin akses lokasi ditolak.")
        }
        static var locationTimeout: String {
            L10n.t("Location timeout. Please check GPS signal.",
                   "Gagal mendapatkan lokasi. Silakan periksa sinyal GPS.")
        }
        static var locationSimulated: String {
            L10n.t("Fake location detected. Turn off any location spoofing app before clocking in.",
                   "Lokasi palsu terdeteksi. Matikan aplikasi pemalsu lokasi sebelum absen.")
        }
        static var locationInaccurate: String {
            L10n.t("GPS accuracy is too low. Move to an open area and try again.",
                   "Akurasi GPS terlalu rendah. Pindah ke area terbuka lalu coba lagi.")
        }

        // MARK: - Validation

        static var emailRequired: String {
            L10n.t("Email cannot be empty", "Email tidak boleh kosong")
        }
        static var emailInvalid: String {
            L10n.t("Invalid email format", "Format email tidak valid")
        }
        static var passwordRequired: String {
            L10n.t("Password cannot be empty", "Kata sandi tidak boleh kosong")
        }
        static var passwordMinLength: String {
            L10n.t("Password must be at least 6 characters", "Kata sandi minimal 6 karakter")
        }
        static func fieldRequired(_ field: String) -> String {
            L10n.t("\(field) cannot be empty", "\(field) tidak boleh kosong")
        }
        static var fileTooLarge: String {
            L10n.t("File is too large. Maximum 2MB.", "File terlalu besar. Maksimal 2MB.")
        }

        // MARK: - Approval status

        static var statusPending: String { L10n.t("Pending", "Menunggu") }
        static var statusApproved: String { L10n.t("Approved", "Disetujui") }
        static var statusRejected: String { L10n.t("Rejected", "Ditolak") }
        static var statusOnProgress: String { L10n.t("In Progress", "Diproses") }
        static var statusCancelled: String { L10n.t("Cancelled", "Dibatalkan") }
        static var a11yNewRequest: String { L10n.t("New request", "Buat pengajuan") }

        // MARK: - Relative dates

        static func submittedOn(_ date: String) -> String {
            L10n.t("Submitted \(date)", "Diajukan \(date)")
        }
        static func submittedDaysAgo(_ days: Int) -> String {
            L10n.t("Submitted \(days) days ago", "Diajukan \(days) hari yang lalu")
        }
        static func submittedHoursAgo(_ hours: Int) -> String {
            L10n.t("Submitted \(hours) hours ago", "Diajukan \(hours) jam yang lalu")
        }
        static var submittedJustNow: String {
            L10n.t("Submitted just now", "Baru saja diajukan")
        }

        // MARK: - Approval timeline

        static var approvalHistory: String { L10n.t("Approval History", "Riwayat Persetujuan") }
        static var unknownUser: String { L10n.t("Unknown", "Tidak Diketahui") }
        static var waitingForApproval: String {
            L10n.t("Waiting for approval", "Menunggu persetujuan")
        }

        // MARK: - Attachment
        //
        // Dipakai AttachmentRow/AttachmentSection di semua layar detail, jadi
        // teksnya tinggal satu tempat (sebelumnya tersebar di tiga file L10n
        // fitur dengan bunyi berbeda).

        static var attachments: String { L10n.t("Attachments", "Lampiran") }
        static var attachment: String { L10n.t("Attachment", "Lampiran") }
        static var attachmentIn: String {
            L10n.t("Check In Attachment", "Lampiran Absen Masuk")
        }
        static var attachmentOut: String {
            L10n.t("Check Out Attachment", "Lampiran Absen Pulang")
        }
        static var viewAttachment: String { L10n.t("View attachment", "Lihat lampiran") }
        static var attachmentUnavailable: String {
            L10n.t("Attachment cannot be opened", "Lampiran tidak bisa dibuka")
        }

        // MARK: - Success dialog

        static var successTitle: String { L10n.t("Success!", "Berhasil!") }
        static var successMessage: String {
            L10n.t("Your request has been submitted successfully.",
                   "Pengajuan Anda telah berhasil dikirim.")
        }
    }
}
