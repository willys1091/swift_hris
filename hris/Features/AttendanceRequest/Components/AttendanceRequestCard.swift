import SwiftUI

struct AttendanceRequestCard: View {
    let item: AttendanceRequestModel

    var body: some View {
        HStack(spacing: 12) {
            DateBlock(date: item.requestDay)
            VStack(alignment: .leading, spacing: 3) {
                Text(timesLine)
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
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

    private var timesLine: String {
        var parts: [String] = []
        if item.isCheckIn != false, let checkIn = item.checkIn, !checkIn.isEmpty {
            parts.append("\(L10n.Dashboard.todayIn) \(DateFormatters.timeOnly(checkIn))")
        }
        if item.isCheckOut != false, let checkOut = item.checkOut, !checkOut.isEmpty {
            parts.append("\(L10n.Dashboard.todayOut) \(DateFormatters.timeOnly(checkOut))")
        }
        return parts.isEmpty ? DateFormatters.full(item.date) : parts.joined(separator: " \u{00b7} ")
    }

    private var detailLine: String {
        var parts: [String] = []
        if let day = item.requestDay {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: L10n.localeIdentifier)
            formatter.dateFormat = "EEEE"
            parts.append(formatter.string(from: day))
        }
        parts.append(L10n.AttendanceRequest.reasonLine(item.reason ?? "-"))
        return parts.joined(separator: " \u{00b7} ")
    }
}
