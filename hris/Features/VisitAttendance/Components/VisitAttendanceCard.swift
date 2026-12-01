import SwiftUI

struct VisitAttendanceCard: View {
    let item: VisitAttendanceModel

    var body: some View {
        HStack(spacing: 12) {
            DateBlock(date: item.visitDay)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.siteName ?? "-")
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(1)
                Text(detailLine)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            StatusPill(status: item.status)
        }
        .padding(12)
        .hrisCard(cornerRadius: 14)
        .accessibilityElement(children: .combine)
    }

    private var detailLine: String {
        var parts: [String] = []
        if item.isCheckIn != false, let checkIn = item.checkIn, !checkIn.isEmpty {
            parts.append("\(L10n.Dashboard.todayIn) \(DateFormatters.timeOnly(checkIn))")
        }
        if item.isCheckOut != false, let checkOut = item.checkOut, !checkOut.isEmpty {
            parts.append("\(L10n.Dashboard.todayOut) \(DateFormatters.timeOnly(checkOut))")
        }
        parts.append(L10n.VisitAttendance.reasonLine(item.reason ?? "-"))
        return parts.joined(separator: " \u{00b7} ")
    }
}

extension VisitAttendanceModel {
    private static let serverTimeZone = TimeZone(identifier: "Asia/Jakarta") ?? .current

    var visitDay: Foundation.Date? {
        guard let date, !date.isEmpty else { return nil }
        if let plain = AttendanceFormatters.apiDate.date(from: String(date.prefix(10))), !date.hasSuffix("Z") {
            return plain
        }
        guard let instant = DateFormatters.parse(date) else { return nil }
        var serverCalendar = Calendar(identifier: .gregorian)
        serverCalendar.timeZone = Self.serverTimeZone
        let parts = serverCalendar.dateComponents([.year, .month, .day], from: instant)
        return AttendanceFormatters.gregorian.date(from: parts)
    }
}
