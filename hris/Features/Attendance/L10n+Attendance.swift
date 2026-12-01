extension L10n {
    enum Attendance {
        // Titles
        static var title: String { L10n.t("Attendance", "Absensi") }
        static var logTitle: String { L10n.t("Attendance Log", "Riwayat Absensi") }

        // Attendance list screen
        static var shiftAction: String { L10n.t("Shift Action", "Aksi Shift") }
        static var shiftActionDescription: String {
            L10n.t(
                "Scan location or take photo to record attendance.",
                "Pindai lokasi atau ambil foto untuk mencatat absensi."
            )
        }
        static var clockIn: String { L10n.t("Clock In", "Absen Masuk") }
        static var clockOut: String { L10n.t("Clock Out", "Absen Pulang") }
        static var todaysLog: String { L10n.t("Today's Log", "Riwayat Hari Ini") }
        static var noLogsToday: String { L10n.t("No logs recorded today", "Belum ada catatan hari ini") }
        static var noLogsTodayHint: String {
            L10n.t("Your clock in and clock out today will appear here.", "Absen masuk dan pulang hari ini akan tercatat di sini.")
        }

        // Attendance log screen
        static var startDate: String { L10n.t("Start Date", "Tanggal Mulai") }
        static var endDate: String { L10n.t("End Date", "Tanggal Selesai") }
        static var checkIn: String { L10n.t("Check In", "Absen Masuk") }
        static var checkOut: String { L10n.t("Check Out", "Absen Pulang") }
        static var dateNotAvailable: String { L10n.t("Date Not Available", "Tanggal Tidak Tersedia") }
        static var noAttendanceData: String { L10n.t("No Attendance Data", "Tidak Ada Data Absensi") }
        static var noAttendanceHint: String {
            L10n.t("Select a date or check filter", "Pilih tanggal atau periksa filter")
        }

        // Live attendance screen
        static func shiftSchedule(_ shift: String) -> String {
            L10n.t("\(shift) shift schedule", "Jadwal Shift \(shift)")
        }
        static var shiftScheduleLoading: String { L10n.t("Loading shift schedule", "Memuat jadwal shift") }
        static var noShiftToday: String { L10n.t("No shift scheduled today", "Tidak ada jadwal shift hari ini") }
        static var viewMap: String { L10n.t("View Map", "Lihat Peta") }
        static var takeSelfie: String { L10n.t("Take Selfie", "Ambil Swafoto") }
        static var yourLocation: String { L10n.t("Your Location", "Lokasi Anda") }
        static var notesOptional: String { L10n.t("Notes (Optional)", "Catatan (Opsional)") }
        static var notesPlaceholder: String {
            L10n.t("Write your reason or notes here...", "Tulis alasan atau catatan Anda di sini...")
        }
        static var retryLocation: String { L10n.t("Retry Location", "Deteksi Ulang Lokasi") }
        static var waitingGps: String { L10n.t("Waiting for GPS signal...", "Menunggu sinyal GPS...") }
        static var forceRetry: String { L10n.t("Force Retry", "Paksa Coba Lagi") }
        static var unableToGetLocation: String {
            L10n.t("Unable to get location.", "Tidak dapat memperoleh lokasi.")
        }
        static var failedToGetLocation: String {
            L10n.t("Failed to get location.", "Gagal memperoleh lokasi.")
        }
        static var locationNotDetected: String {
            L10n.t("Location not detected yet.", "Lokasi belum terdeteksi.")
        }
        static var deviceBlockedTitle: String { L10n.t("Clock In From Your Phone", "Absen Hanya dari HP") }
        static var deviceBlockedBody: String {
            L10n.t(
                "This app is running on an emulator or a computer. Attendance can only be recorded from a real phone.",
                "Aplikasi ini terdeteksi berjalan di emulator atau komputer. Absen hanya bisa dilakukan dari HP asli."
            )
        }
        static func deviceBlockedCode(_ code: String) -> String {
            L10n.t("Code: \(code)", "Kode: \(code)")
        }
        static var locationRequiredTitle: String { L10n.t("Location Access Required", "Izin Lokasi Wajib") }
        static var locationRequiredBody: String {
            L10n.t(
                "Attendance can only be recorded after you allow location access.",
                "Absensi hanya bisa dilakukan setelah akses lokasi diizinkan."
            )
        }
        static var locationDeniedGuide: String {
            L10n.t(
                "Attendance can only be recorded with your location. Open Settings, tap Location, then choose \"While Using the App\".",
                "Absensi hanya bisa dilakukan dengan lokasi Anda. Buka Pengaturan, ketuk Lokasi, lalu pilih \"Saat App Aktif\"."
            )
        }
        static var locationServicesOffGuide: String {
            L10n.t(
                "Location Services (GPS) are turned off. Turn them on in Settings > Privacy & Security > Location Services.",
                "Layanan Lokasi (GPS) di perangkat Anda mati. Aktifkan di Pengaturan > Privasi & Keamanan > Layanan Lokasi."
            )
        }
        static var locationPreciseGuide: String {
            L10n.t(
                "Attendance needs your precise location. Open Settings, tap Location, then turn on Precise Location.",
                "Absensi memerlukan lokasi yang tepat. Buka Pengaturan, ketuk Lokasi, lalu aktifkan Lokasi Tepat."
            )
        }
        static var allowLocation: String { L10n.t("Allow Location", "Izinkan Lokasi") }
        static var requestOnProgress: String { L10n.t("In Progress", "Diproses") }
        static var requestCancelled: String { L10n.t("Cancelled", "Dibatalkan") }
        static var calendarLoadFailed: String {
            L10n.t("Some calendar data couldn't be loaded. Tap to retry.", "Sebagian data kalender gagal dimuat. Ketuk untuk coba lagi.")
        }
        static var legendStatus: String { L10n.t("Status", "Status") }
        static var retakeSelfie: String { L10n.t("Retake", "Ambil Ulang") }
        static var openSettings: String { L10n.t("Open Settings", "Buka Pengaturan") }
        static var cameraDenied: String {
            L10n.t(
                "Camera access is turned off. Allow it in Settings to take a selfie.",
                "Akses kamera dimatikan. Izinkan di Pengaturan untuk mengambil swafoto."
            )
        }
        static var cameraUnavailable: String {
            L10n.t("Camera is not available on this device.", "Kamera tidak tersedia di perangkat ini.")
        }
        static var failedTakePhoto: String {
            L10n.t("Failed to take photo. Please try again.", "Gagal mengambil foto. Silakan coba lagi.")
        }
        static var selfieRequired: String {
            L10n.t(
                "Selfie is required. Please switch to Camera mode.",
                "Swafoto wajib diambil. Silakan beralih ke mode Kamera."
            )
        }
        static var faceNotDetected: String {
            L10n.t(
                "No face detected. Make sure your face is clearly visible in the camera, then try again.",
                "Wajah tidak terdeteksi. Pastikan wajah Anda terlihat jelas di kamera, lalu coba lagi."
            )
        }
        static var faceNotFull: String {
            L10n.t(
                "Your whole face must be in the frame and facing the camera. Hold the phone straight in front of your face, then try again.",
                "Seluruh wajah harus terlihat di kamera dan menghadap lurus. Posisikan HP tepat di depan wajah, lalu coba lagi."
            )
        }
        static var faceMultiple: String {
            L10n.t(
                "Only your own face may be in the selfie. Make sure no one else is in the frame, then try again.",
                "Swafoto hanya boleh berisi wajah Anda sendiri. Pastikan tidak ada orang lain di kamera, lalu coba lagi."
            )
        }
        static var faceCovered: String {
            L10n.t(
                "Don't cover your face. Move your hand away from your face, then try again.",
                "Jangan menutupi wajah. Jauhkan tangan dari wajah, lalu coba lagi."
            )
        }
        static var eyesClosed: String {
            L10n.t(
                "Keep your eyes open and look at the camera, then try again.",
                "Buka mata dan lihat ke kamera, lalu coba lagi."
            )
        }
        static var faceNotLive: String {
            L10n.t(
                "The selfie must show your real face, not a photo or a screen.",
                "Swafoto harus wajah asli Anda, bukan foto atau layar."
            )
        }
        /// Kode ukur kedalaman di bawah pesan faceNotLive, untuk tim IT bila
        /// ada wajah asli yang salah ditolak; lihat FaceDepth.Reading.code.
        static func faceCheckCode(_ code: String) -> String {
            L10n.t("Code: \(code)", "Kode: \(code)")
        }
        static func submitSuccess(_ action: String) -> String {
            L10n.t("\(action) submitted successfully!", "\(action) berhasil dikirim!")
        }
        static var failedSubmitAttendance: String {
            L10n.t("Failed to submit attendance.", "Gagal mengirim absensi.")
        }

        // Errors
        static func unexpectedError(_ detail: String) -> String {
            L10n.t(
                "An unexpected error occurred: \(detail)",
                "Terjadi kesalahan tak terduga: \(detail)"
            )
        }
    }
}
