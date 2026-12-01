import SwiftUI

struct AttendanceLogRow: View {
    let item: AttendanceModel
    var compact = false

    private var accent: Color {
        item.isCheckIn ? Color(hex: 0x36B37E) : AppColors.red
    }

    var body: some View {
        HStack(spacing: 0) {
            dateColumn
                .frame(width: compact ? 50 : 60)
            Rectangle()
                .fill(AppColors.grey.opacity(compact ? 0.2 : 0.15))
                .frame(width: 1, height: compact ? 40 : 50)
                .padding(.leading, compact ? 12 : 16)
            typeIcon
                .padding(.leading, compact ? 12 : 16)
            details
                .padding(.leading, 12)
            if let selfie = item.selfie, !selfie.isEmpty {
                thumb(selfie)
            }
        }
    }

    private var dateColumn: some View {
        VStack(spacing: 0) {
            Text(item.checkInOut.map { AttendanceFormatters.dayNumber.string(from: $0) } ?? "-")
                .appFont(compact ? 20 : 24, weight: .bold)
                .foregroundStyle(AppColors.primaryText)
            Text(item.checkInOut.map { AttendanceFormatters.monthShort.string(from: $0) } ?? "-")
                .appFont(compact ? 12 : 14, weight: .semibold)
                .foregroundStyle(AppColors.textBody)
        }
    }

    private var typeIcon: some View {
        Image(systemName: item.isCheckIn ? "arrow.right.to.line" : "arrow.left.to.line")
            .appFont(compact ? 14 : 16, weight: .semibold)
            .foregroundStyle(accent)
            .frame(width: compact ? 34 : 36, height: compact ? 34 : 36)
            .background(accent.opacity(0.1), in: Circle())
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(item.isCheckIn ? L10n.Attendance.checkIn : L10n.Attendance.checkOut)
                .appFont(compact ? 13 : 14, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
            Text(item.checkInOut != nil ? item.formattedTime : "--:--")
                .appFont(compact ? 14 : 16, weight: .semibold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, compact ? 2 : 4)
            if let location = item.location, !location.isEmpty {
                Text(location)
                    .appFont(compact ? 10 : 11)
                    .foregroundStyle(AppColors.grey)
                    .lineLimit(1)
                    .padding(.top, compact ? 2 : 4)
            }
            if let notes = item.notes?.trimmingCharacters(in: .whitespacesAndNewlines), !notes.isEmpty {
                AttendanceNoteView(text: notes, fontSize: compact ? 10 : 11)
                    .padding(.top, compact ? 2 : 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func thumb(_ selfie: String) -> some View {
        AsyncImage(url: URL(string: UrlHelper.photo(selfie))) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            AppColors.background
        }
        .frame(width: compact ? 35 : 40, height: compact ? 35 : 40)
        .clipShape(RoundedRectangle(cornerRadius: compact ? 6 : 8))
    }
}
