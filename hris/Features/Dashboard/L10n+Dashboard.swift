extension L10n {
    enum Dashboard {
        // Screen
        static var title: String { L10n.t("Dashboard", "Dasbor") }
        static var quickAccess: String { L10n.t("Quick Access", "Akses Cepat") }
        static var onLeaveToday: String { L10n.t("On Leave Today", "Cuti Hari Ini") }
        static var birthdayToday: String { L10n.t("Birthday Today", "Ulang Tahun Hari Ini") }
        static var companyNews: String { L10n.t("Company News", "Berita Perusahaan") }
        static var noNews: String { L10n.t("No news available.", "Belum ada berita.") }
        static var unknown: String { L10n.t("Unknown", "Tidak Diketahui") }

        // Quick access tiles (keys stay English for routing; display uses quickTitle)
        static var quickAttendance: String { L10n.t("Attendance", "Absensi") }
        static var quickLog: String { L10n.t("Log", "Riwayat") }
        static var quickAttendanceRequest: String { L10n.t("Attendance Request", "Pengajuan Absensi") }
        static var quickLeave: String { L10n.t("Leave", "Cuti") }
        static var quickVisit: String { L10n.t("Visit", "Kunjungan") }
        static var quickMobile: String { L10n.t("Mobile Claim", "Klaim Mobile") }
        static var quickPerformance: String { L10n.t("Performance Review", "Penilaian Kinerja") }

        static func quickTitle(_ key: String) -> String {
            switch key {
            case "Attendance": quickAttendance
            case "Log": quickLog
            case "Attendance Request": quickAttendanceRequest
            case "Leave": quickLeave
            case "Visit": quickVisit
            case "Mobile": quickMobile
            case "Performance": quickPerformance
            case "News": quickNews
            default: key
            }
        }

        // Today card
        static var today: String { L10n.t("Today", "Hari Ini") }
        static var todayNotStarted: String { L10n.t("Not clocked in", "Belum Absen") }
        static var todayWorking: String { L10n.t("Working", "Sedang Bekerja") }
        static var todayDone: String { L10n.t("Done", "Selesai") }
        static var todayOnLeave: String { L10n.t("On leave", "Cuti") }
        static var todayScheduledOff: String { L10n.t("Day off", "Libur Terjadwal") }
        static var todayHoliday: String { L10n.t("Holiday", "Hari Libur") }
        static var todayWeekend: String { L10n.t("Weekend", "Akhir Pekan") }
        static var todayLoading: String { L10n.t("Loading today's attendance", "Memuat absensi hari ini") }
        static var todayIn: String { L10n.t("In", "Masuk") }
        static var todayOut: String { L10n.t("Out", "Pulang") }
        static var todayOnTime: String { L10n.t("On time", "Tepat waktu") }
        static var viewHistory: String { L10n.t("View History", "Lihat Riwayat") }
        static var todayLoadFailed: String {
            L10n.t("Couldn't load today's attendance.", "Gagal memuat absensi hari ini.")
        }
        static func todayLate(_ minutes: Int) -> String {
            let hours = minutes / 60
            let rest = minutes % 60
            let duration: String
            if hours == 0 {
                duration = L10n.t("\(rest) min", "\(rest) mnt")
            } else if rest == 0 {
                duration = L10n.t("\(hours) h", "\(hours) jam")
            } else {
                duration = L10n.t("\(hours) h \(rest) min", "\(hours) jam \(rest) mnt")
            }
            return L10n.t("Late \(duration)", "Terlambat \(duration)")
        }

        // Hero card
        static func duration(_ minutes: Int) -> String {
            let hours = minutes / 60
            let rest = minutes % 60
            if hours == 0 { return L10n.t("\(rest)m", "\(rest)m") }
            return L10n.t("\(hours)h \(rest)m", "\(hours)j \(rest)m")
        }
        static func ringOfHours(_ hours: Int) -> String { L10n.t("OF \(hours) HRS", "DARI \(hours) JAM") }
        static var ringWorking: String { L10n.t("WORKING", "BEKERJA") }
        static var ringTotal: String { L10n.t("WORKED", "TOTAL KERJA") }
        static var ringShiftStarts: String { L10n.t("SHIFT STARTS", "MULAI SHIFT") }
        static var ringOnLeave: String { L10n.t("ON LEAVE", "CUTI") }
        static var ringDayOff: String { L10n.t("DAY OFF", "LIBUR") }
        static var ringHoliday: String { L10n.t("HOLIDAY", "HARI LIBUR") }
        static var ringWeekend: String { L10n.t("WEEKEND", "AKHIR PEKAN") }
        static var todayNotYet: String { L10n.t("Not yet", "Belum absen") }
        static var brand: String { L10n.t("AGLIFT HRIS", "AGLIFT HRIS") }

        // Office today
        static var officeToday: String { L10n.t("Today at the Office", "Hari Ini di Kantor") }
        static var noOneOnLeave: String { L10n.t("No one is on leave", "Tidak ada yang cuti") }
        static var noOneOnLeaveHint: String {
            L10n.t("Colleagues on leave will appear here.", "Rekan yang cuti akan tampil di sini.")
        }
        static func onLeaveCount(_ count: Int) -> String {
            L10n.t("\(count) on leave today", "\(count) orang cuti hari ini")
        }
        static var birthdaysThisMonth: String { L10n.t("Birthdays this month", "Ulang tahun bulan ini") }
        static var noBirthdays: String { L10n.t("No birthdays this month", "Tidak ada ulang tahun bulan ini") }
        static var noBirthdaysHint: String {
            L10n.t("Colleagues' birthdays will appear here.", "Ulang tahun rekan akan tampil di sini.")
        }
        static var birthdayTodayBadge: String { L10n.t("Today", "Hari ini") }
        static var birthdaysAllPassed: String { L10n.t("All have passed", "Semua sudah lewat") }
        static var birthdayGroupUpcoming: String { L10n.t("Upcoming", "Akan datang") }
        static var birthdayGroupPassed: String { L10n.t("Passed", "Sudah lewat") }
        static func leaveUntil(_ date: String) -> String { L10n.t("until \(date)", "s/d \(date)") }
        static var leaveTodayOnly: String { L10n.t("Today only", "Hari ini saja") }
        static var onLeaveTodayTitle: String { L10n.t("On leave today", "Cuti hari ini") }
        static func othersCount(_ count: Int) -> String {
            L10n.t("\(count) more", "\(count) orang lainnya")
        }
        static var peopleUnit: String { L10n.t("people", "orang") }
        static var birthdayTodayTitle: String { L10n.t("Birthday today", "Ulang tahun hari ini") }
        static var nextBirthdayTitle: String { L10n.t("Next birthday", "Ulang tahun berikutnya") }
        static var birthdayTodayCheer: String { L10n.t("Today \u{1F389}", "Hari ini \u{1F389}") }
        static func moreBirthdaysToday(_ count: Int) -> String {
            L10n.t("+\(count) more celebrating today", "+\(count) lagi berulang tahun hari ini")
        }
        static func nextBirthdayLine(_ name: String, _ when: String) -> String {
            L10n.t("Next: \(name) \u{00b7} \(when)", "Berikutnya: \(name) \u{00b7} \(when)")
        }
        static func birthdaysThisMonthCount(_ count: Int) -> String {
            L10n.t("\(count) birthdays earlier this month", "\(count) ulang tahun di awal bulan ini")
        }
        static var tomorrow: String { L10n.t("Tomorrow", "Besok") }
        static func inDays(_ count: Int) -> String { L10n.t("in \(count) days", "\(count) hari lagi") }
        static func a11yBirthday(_ name: String, _ date: String) -> String {
            L10n.t("\(name), birthday \(date)", "\(name), ulang tahun \(date)")
        }
        static func a11yBirthdayToday(_ name: String) -> String {
            L10n.t("\(name), birthday today", "\(name), ulang tahun hari ini")
        }
        static func a11yOnLeaveUntil(_ name: String, _ date: String) -> String {
            L10n.t("\(name), on leave until \(date)", "\(name), cuti sampai \(date)")
        }
        static func a11yOnLeaveTodayOnly(_ name: String) -> String {
            L10n.t("\(name), on leave today only", "\(name), cuti hari ini saja")
        }

        // News
        static var quickNews: String { L10n.t("News", "Berita") }
        static var noNewsTitle: String { L10n.t("No news yet", "Belum ada berita") }
        static var noNewsHint: String {
            L10n.t("Announcements from HR will appear here.", "Pengumuman dari HR akan muncul di sini.")
        }

        // News card
        static var noTitle: String { L10n.t("No Title", "Tanpa Judul") }
        static var readMore: String { L10n.t("Read More", "Baca Selengkapnya") }

        // View model errors
        static var sessionExpired: String {
            L10n.t("Session expired. Please log in again.", "Sesi Anda telah berakhir. Silakan masuk kembali.")
        }
        static var loadEmployeeInfoFailed: String {
            L10n.t("Failed to load employee info.", "Gagal memuat info karyawan.")
        }
    }
}
