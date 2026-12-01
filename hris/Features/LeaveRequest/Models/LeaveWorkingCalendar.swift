import Foundation

/// Kalender hari kerja cabang untuk aturan "Maximum Days Per Request".
/// Hari kerja = hari yang bukan weekend cabang dan tidak berada di rentang hari libur.
/// Harus sama dengan LeaveRequestService::validateLeaveRules di server dan form PWA
/// (calcMaxEndDate / requestedDays). Semua perbandingan berbasis tanggal saja.
struct LeaveWorkingCalendar {
    /// Batas putaran pencarian (± 3 tahun) agar data weekend/libur yang menutup
    /// semua hari tidak membuat UI menggantung.
    static let searchLimitDays = 366 * 3

    private static let weekdayNames = [
        "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"
    ]

    private let calendar: Calendar
    private let weekends: Set<String>
    /// Rentang libur sebagai kunci yyyyMMdd agar bebas pergeseran zona waktu.
    private let holidayKeys: [ClosedRange<Int>]

    init(weekendDays: [String], holidays: [HolidayRange], timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        self.calendar = calendar
        weekends = Set(weekendDays.map { $0.trimmingCharacters(in: .whitespaces).lowercased() })
        holidayKeys = holidays.compactMap { holiday in
            guard let start = Self.parseDayKey(holiday.startDate) else { return nil }
            let end = Self.parseDayKey(holiday.endDate) ?? start
            return start <= end ? start...end : nil
        }
    }

    /// Weekend menutup 7 hari: hitungan hari kerja tidak bermakna, pakai aturan kalender.
    private var coversWholeWeek: Bool {
        Self.weekdayNames.allSatisfy(weekends.contains)
    }

    func isWorkingDay(_ date: Date) -> Bool {
        let weekday = calendar.component(.weekday, from: date)
        if weekends.contains(Self.weekdayNames[weekday - 1]) { return false }
        let key = dayKey(for: date)
        return !holidayKeys.contains { $0.contains(key) }
    }

    /// Tanggal selesai terjauh untuk maks `maxDays` hari per pengajuan.
    /// Kalender: mulai + (N − 1) hari. Hari kerja: hari kerja ke-N sejak tanggal mulai
    /// (inklusif; tanggal mulai yang bukan hari kerja tidak dihitung).
    func maxEndDate(from start: Date, maxDays: Int, isWorking: Bool) -> Date {
        guard maxDays > 0 else { return start }
        let calendarMax = calendar.date(byAdding: .day, value: maxDays - 1, to: start) ?? start
        guard isWorking, !coversWholeWeek else { return calendarMax }
        var counted = 0
        for offset in 0..<Self.searchLimitDays {
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { break }
            if isWorkingDay(date) {
                counted += 1
                if counted >= maxDays { return date }
            }
        }
        return calendarMax
    }

    /// Jumlah hari yang dibandingkan dengan maks hari jenis cuti: hari kerja dari
    /// mulai sampai selesai (inklusif) untuk tipe kerja, selain itu rentang kalender.
    func requestedDays(from start: Date, to end: Date, isWorking: Bool) -> Int {
        let span = (calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: start),
            to: calendar.startOfDay(for: end)
        ).day ?? 0) + 1
        guard isWorking, span > 0, !coversWholeWeek else { return span }
        return (0..<span).reduce(0) { count, offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return count }
            return isWorkingDay(date) ? count + 1 : count
        }
    }

    private func dayKey(for date: Date) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    /// "YYYY-MM-DD" (boleh diikuti jam) → kunci yyyyMMdd tanpa konversi zona waktu.
    private static func parseDayKey(_ value: String) -> Int? {
        let parts = value.prefix(10).split(separator: "-")
        guard parts.count == 3,
              let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]),
              (1...12).contains(month), (1...31).contains(day)
        else { return nil }
        return year * 10_000 + month * 100 + day
    }
}
