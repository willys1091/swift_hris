import Foundation
import Observation

@MainActor
@Observable
final class AttendanceViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var errorMessage: String?
    var attendanceList: [AttendanceModel] = []
    var nextCursor: String?
    var hasMore = true
    var selectedDate: Foundation.Date?
    private(set) var today: AttendanceToday?
    private(set) var isLoadingToday = false
    private(set) var todayFailed = false
    private var todayGeneration = 0
    private var sessionGeneration = 0

    private(set) var cachedRanges: [String: [AttendanceModel]] = [:]
    private(set) var loadingRanges: Set<String> = []
    private(set) var cacheRevision = 0

    private static let rangePageSize = 100
    private static let rangeMaxPages = 24

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    static func monthInterval(of date: Foundation.Date) -> (start: Foundation.Date, end: Foundation.Date) {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return (date, date) }
        let end = calendar.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
        return (interval.start, end)
    }

    /// Tulis ringkasan hari ini untuk widget.
    ///
    /// `coversToday` sengaja eksplisit: memuat bulan lama tidak boleh menimpa
    /// status hari ini dengan "belum clock-in" hanya karena rentang yang diminta
    /// memang tidak memuat hari ini.
    private func publishWidgetSnapshot(coversToday: Bool) {
        guard coversToday else { return }
        Task { await fetchToday() }
    }

    var todaySummary: AttendanceToday? {
        guard let today, today.dateKey == AttendanceWidgetStore.dateKey() else { return nil }
        return today
    }

    func fetchToday() async {
        guard !isLoadingToday else { return }
        isLoadingToday = true
        let generation = todayGeneration
        defer {
            if generation == todayGeneration {
                isLoadingToday = false
            }
        }

        let dateKey = AttendanceWidgetStore.dateKey()
        do {
            let data = try await api.get("/attendance", query: ["group": "day", "date": dateKey])
            let summary = AttendanceToday(try api.decode(AttendanceDayResponse.self, from: data), dateKey: dateKey)
            guard generation == todayGeneration else { return }
            today = summary
            todayFailed = false
            AttendanceWidgetStore.save(
                AttendanceWidgetSnapshot(
                    dateKey: dateKey,
                    checkInAt: summary.checkInAt,
                    checkOutAt: summary.checkOutAt,
                    shiftName: summary.shiftName,
                    updatedAt: Foundation.Date()
                )
            )
        } catch {
            if Task.isCancelled || generation != todayGeneration { return }
            todayFailed = true
        }
    }

    func resetSession() {
        sessionGeneration += 1
        resetToday()
        cachedRanges.removeAll()
        loadingRanges.removeAll()
        isLoading = false
        attendanceList = []
        nextCursor = nil
        hasMore = true
        selectedDate = nil
        errorMessage = nil
        cacheRevision += 1
    }

    func resetToday() {
        todayGeneration += 1
        today = nil
        todayFailed = false
        isLoadingToday = false
    }

    private func rangeKey(_ from: Foundation.Date, _ to: Foundation.Date) -> String {
        let formatter = AttendanceFormatters.apiDate
        return "\(formatter.string(from: from))|\(formatter.string(from: to))"
    }

    func logs(from: Foundation.Date, to: Foundation.Date) -> [AttendanceModel]? {
        cachedRanges[rangeKey(from, to)]
    }

    func logs(inMonthOf date: Foundation.Date) -> [AttendanceModel]? {
        let month = Self.monthInterval(of: date)
        return logs(from: month.start, to: month.end)
    }

    func isRangeLoading(from: Foundation.Date, to: Foundation.Date) -> Bool {
        loadingRanges.contains(rangeKey(from, to))
    }

    func isMonthLoading(_ date: Foundation.Date) -> Bool {
        let month = Self.monthInterval(of: date)
        return isRangeLoading(from: month.start, to: month.end)
    }

    func fetchMonth(_ date: Foundation.Date, force: Bool = false) async {
        let month = Self.monthInterval(of: date)
        await fetchRange(from: month.start, to: month.end, force: force)
    }

    func fetchRange(from: Foundation.Date, to: Foundation.Date, force: Bool = false) async {
        let key = rangeKey(from, to)
        if loadingRanges.contains(key) { return }
        if !force && cachedRanges[key] != nil { return }

        loadingRanges.insert(key)
        errorMessage = nil
        let generation = sessionGeneration
        defer {
            if generation == sessionGeneration {
                loadingRanges.remove(key)
            }
        }

        var collected: [AttendanceModel] = []
        var seen = Set<String>()
        var cursor: String?

        do {
            for _ in 0..<Self.rangeMaxPages {
                var params: [String: Any] = [
                    "limit": Self.rangePageSize,
                    "from": AttendanceFormatters.apiDate.string(from: from),
                    "to": AttendanceFormatters.apiDate.string(from: to)
                ]
                if let cursor {
                    params["cursor"] = cursor
                }

                let data = try await api.get("/attendance", query: params)
                guard generation == sessionGeneration else { return }
                let parsed = try api.decode(AttendanceResponse.self, from: data)

                var added = 0
                for item in parsed.payload ?? [] {
                    let identity = item.id.map(String.init)
                        ?? "\(item.type ?? "")@\(item.checkInOut?.timeIntervalSince1970 ?? 0)"
                    if seen.insert(identity).inserted {
                        collected.append(item)
                        added += 1
                    }
                }

                cursor = parsed.meta?.nextCursor
                if added == 0 || cursor == nil || parsed.meta?.hasMore != true { break }
            }
            cachedRanges[key] = collected
            cacheRevision += 1

            let todayKey = AttendanceWidgetStore.dateKey()
            let fromKey = AttendanceFormatters.apiDate.string(from: from)
            let toKey = AttendanceFormatters.apiDate.string(from: to)
            publishWidgetSnapshot(coversToday: fromKey <= todayKey && todayKey <= toKey)
        } catch let error as ApiError {
            guard generation == sessionGeneration else { return }
            errorMessage = error.errorDescription
        } catch {
            guard generation == sessionGeneration else { return }
            errorMessage = L10n.Attendance.unexpectedError(error.localizedDescription)
        }
    }

    func setSelectedDate(_ newDate: Foundation.Date?, fetchImmediately: Bool = true) async {
        selectedDate = newDate
        if fetchImmediately {
            await fetchAttendanceLogs(isRefresh: true)
        }
    }

    func clearFilter() async {
        selectedDate = nil
        await fetchAttendanceLogs(isRefresh: true)
    }

    func fetchAttendanceLogs(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
        }
        let generation = sessionGeneration
        defer {
            if generation == sessionGeneration {
                isLoading = false
            }
        }

        var params: [String: Any] = ["limit": 10]
        if let selectedDate {
            params["date"] = AttendanceFormatters.apiDate.string(from: selectedDate)
        }
        if let cursor {
            params["cursor"] = cursor
        }

        do {
            let data = try await api.get("/attendance", query: params)
            guard generation == sessionGeneration else { return }
            let parsed = try api.decode(AttendanceResponse.self, from: data)
            nextCursor = parsed.meta?.nextCursor
            hasMore = parsed.meta?.hasMore ?? false

            if let payload = parsed.payload {
                if isRefresh {
                    attendanceList = payload
                } else {
                    let existingIds = Set(attendanceList.map { $0.id.map(String.init) ?? "null" })
                    let unique = payload.filter { !existingIds.contains($0.id.map(String.init) ?? "null") }
                    if unique.isEmpty {
                        hasMore = false
                    } else {
                        attendanceList.append(contentsOf: unique)
                    }
                }
            } else if isRefresh {
                attendanceList = []
            }

            // Feed tanpa filter selalu memuat baris terbaru, jadi status hari ini
            // ikut di dalamnya. Kalau sedang difilter per tanggal, jangan dipakai.
            publishWidgetSnapshot(coversToday: selectedDate == nil)
        } catch let error as ApiError {
            guard generation == sessionGeneration else { return }
            errorMessage = error.errorDescription
        } catch {
            guard generation == sessionGeneration else { return }
            errorMessage = L10n.Attendance.unexpectedError(error.localizedDescription)
        }
    }

    func submitAttendance(
        type: String,
        latitude: String,
        longitude: String,
        accuracy: Double? = nil,
        isMocked: Bool? = nil,
        imageData: Foundation.Data? = nil,
        notes: String? = nil
    ) async -> Bool {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        var files: [MultipartFilePart] = []
        if let imageData {
            files.append(
                MultipartFilePart(
                    data: imageData,
                    name: "files",
                    filename: "selfie_\(Int(Foundation.Date().timeIntervalSince1970)).jpg",
                    mimeType: "image/jpeg"
                )
            )
        }
        var fields: [String: Any] = [
            "type": type,
            "latitude": latitude,
            "longitude": longitude,
            "notes": notes ?? ""
        ]

        // Akurasi fix ikut dikirim supaya server bisa menilai radius terhadap
        // lingkaran ketidakpastian, bukan terhadap satu titik yang dianggap
        // pasti. Dihilangkan kalau tidak diketahui - server memperlakukan
        // ketiadaannya sebagai nol toleransi, sama seperti sebelum ini ada.
        if let accuracy, accuracy > 0 {
            fields["accuracy"] = String(format: "%.1f", accuracy)
        }

        if let isMocked {
            fields["is_mocked"] = isMocked ? "1" : "0"
        }

        do {
            try await api.postMultipart("/attendance", fields: fields, files: files)
            cachedRanges.removeAll()
            cacheRevision += 1
            async let logs: Void = fetchAttendanceLogs(isRefresh: true)
            async let refreshedToday: Void = fetchToday()
            _ = await (logs, refreshedToday)
            return true
        } catch let error as ApiError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = L10n.Attendance.unexpectedError(error.localizedDescription)
            return false
        }
    }
}
