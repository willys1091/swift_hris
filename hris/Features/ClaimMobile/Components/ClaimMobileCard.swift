import SwiftUI

struct ClaimMobileCard: View {
    let item: ClaimMobile

    var body: some View {
        HStack(spacing: 12) {
            DateBlock(date: item.purchaseDay)
            VStack(alignment: .leading, spacing: 3) {
                Text(CurrencyFormatter.tryFormatRupiah(item.amount))
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .monospacedDigit()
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
        [item.phone, item.remarks]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " \u{00b7} ")
    }
}

extension ClaimMobile {
    private static let serverTimeZone = TimeZone(identifier: "Asia/Jakarta") ?? .current

    var purchaseDay: Foundation.Date? {
        let source = purchaseDate.flatMap { $0.isEmpty ? nil : $0 } ?? createdAt
        guard let source, !source.isEmpty else { return nil }
        if let plain = AttendanceFormatters.apiDate.date(from: String(source.prefix(10))), !source.hasSuffix("Z") {
            return plain
        }
        guard let instant = DateFormatters.parse(source) else { return nil }
        var serverCalendar = Calendar(identifier: .gregorian)
        serverCalendar.timeZone = Self.serverTimeZone
        let parts = serverCalendar.dateComponents([.year, .month, .day], from: instant)
        return AttendanceFormatters.gregorian.date(from: parts)
    }
}
