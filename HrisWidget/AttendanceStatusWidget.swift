import AppIntents
import SwiftUI
import WidgetKit

struct AttendanceEntry: TimelineEntry {
    let date: Date
    let snapshot: AttendanceWidgetSnapshot?
}

struct AttendanceProvider: TimelineProvider {
    func placeholder(in context: Context) -> AttendanceEntry {
        AttendanceEntry(date: Date(), snapshot: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (AttendanceEntry) -> Void) {
        completion(AttendanceEntry(date: Date(), snapshot: AttendanceWidgetStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AttendanceEntry>) -> Void) {
        let entry = AttendanceEntry(date: Date(), snapshot: AttendanceWidgetStore.load())
        // Isi widget berubah karena aksi user di app (yang memicu reload lewat
        // WidgetCenter), bukan karena waktu. Refresh harian hanya dibutuhkan
        // supaya status hari lalu tidak ikut terbawa lewat tengah malam.
        let nextMidnight = Calendar.current.nextDate(
            after: Date(),
            matching: DateComponents(hour: 0, minute: 1),
            matchingPolicy: .nextTime
        ) ?? Date().addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

struct AttendanceStatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: AttendanceWidgetStore.widgetKind, provider: AttendanceProvider()) { entry in
            AttendanceWidgetView(entry: entry)
        }
        .configurationDisplayName("Absensi Hari Ini")
        .description("Status clock-in dan clock-out hari ini.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryCircular])
    }
}

private enum AttendanceStage {
    case notStarted
    case working
    case done

    init(_ snapshot: AttendanceWidgetSnapshot?) {
        guard let checkInAt = snapshot?.checkInAt else { self = .notStarted; return }
        if let checkOutAt = snapshot?.checkOutAt, checkOutAt > checkInAt {
            self = .done
        } else {
            self = .working
        }
    }

    var label: String {
        switch self {
        case .notStarted: "Belum clock-in"
        case .working: "Belum pulang"
        case .done: "Selesai"
        }
    }

    var icon: String {
        switch self {
        case .notStarted: "clock.badge.questionmark"
        case .working: "clock.badge.checkmark"
        case .done: "checkmark.circle"
        }
    }

    var tint: Color {
        switch self {
        case .notStarted: Color(light: 0x8A5200, dark: 0xFFB44D)
        case .working: AppColors.primaryText
        case .done: Color(light: 0x17704C, dark: 0x4FD69C)
        }
    }
}

private enum AttendanceTint {
    static let checkIn = Color(light: 0x17704C, dark: 0x4FD69C)
    static let checkInSolid = Color(hex: 0x2E9E6B)
    static let checkOutSolid = Color(hex: 0xE0574B)
}

struct AttendanceWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AttendanceEntry

    private var snapshot: AttendanceWidgetSnapshot? { entry.snapshot }
    private var stage: AttendanceStage { AttendanceStage(snapshot) }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private func time(_ date: Date?) -> String {
        date.map { Self.timeFormatter.string(from: $0) } ?? "--:--"
    }

    var body: some View {
        content
            .containerBackground(for: .widget) {
                switch family {
                case .accessoryCircular, .accessoryRectangular, .accessoryInline:
                    Color.clear
                default:
                    cardBackground
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCircular: circular
        case .accessoryRectangular: rectangular
        case .systemMedium: medium
        default: small
        }
    }

    private var cardBackground: some View {
        ZStack {
            LinearGradient(
                colors: [Color(light: 0xFFFFFF, dark: 0x1B1B20), Color(light: 0xF3F1FF, dark: 0x131318)],
                startPoint: .top,
                endPoint: .bottom
            )
            RadialGradient(
                colors: [stage.tint.opacity(0.26), .clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 140
            )
        }
    }

    private var header: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(stage.tint)
                .frame(width: 6, height: 6)
            Text("ABSENSI")
                .font(.system(size: 10, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(AppColors.textBody)
            Spacer(minLength: 0)
        }
        .accessibilityHidden(true)
    }

    private var statusTitle: some View {
        Text(stage.label)
            .font(.system(size: family == .systemMedium ? 20 : 16, weight: .bold, design: .rounded))
            .foregroundStyle(stage.tint)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Spacer(minLength: 5)
            statusTitle
            Spacer(minLength: 5)
            compactTimes
            Spacer(minLength: 7)
            actionButton
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var medium: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                header
                Spacer(minLength: 8)
                statusTitle
                elapsed
                Spacer(minLength: 8)
                if let shift = snapshot?.shiftName, !shift.isEmpty {
                    shiftChip(shift)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 8) {
                timesCard
                actionButton
            }
            .frame(width: 146)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var elapsed: some View {
        if let start = snapshot?.checkInAt {
            HStack(spacing: 4) {
                Image(systemName: "timer")
                    .font(.system(size: 10, weight: .semibold))
                if let end = snapshot?.checkOutAt {
                    Text(durationText(from: start, to: end))
                } else {
                    Text(start, style: .timer)
                }
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(AppColors.textBody)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.top, 3)
        }
    }

    private func durationText(from start: Date, to end: Date) -> String {
        let minutes = max(0, Int(end.timeIntervalSince(start) / 60))
        let hours = minutes / 60
        return hours > 0 ? "\(hours)j \(minutes % 60)m" : "\(minutes)m"
    }

    private func shiftChip(_ shift: String) -> some View {
        Text(shift)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(AppColors.textBody)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(AppColors.glass(0.65), in: Capsule())
            .overlay(Capsule().stroke(AppColors.separator, lineWidth: 0.5))
    }

    private var compactTimes: some View {
        HStack(spacing: 0) {
            compactTime(icon: "arrow.down.left", date: snapshot?.checkInAt, tint: AttendanceTint.checkIn)
            Spacer(minLength: 4)
            compactTime(icon: "arrow.up.right", date: snapshot?.checkOutAt, tint: AppColors.red)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(AppColors.glass(0.65), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(AppColors.separator, lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Masuk \(time(snapshot?.checkInAt)), pulang \(time(snapshot?.checkOutAt))")
    }

    private func compactTime(icon: String, date: Date?, tint: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(date == nil ? AppColors.grey : tint)
            Text(time(date))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(date == nil ? AppColors.grey : AppColors.textTitle)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private var timesCard: some View {
        VStack(spacing: 0) {
            timeRow(
                icon: "arrow.down.left.circle.fill",
                label: "Masuk",
                date: snapshot?.checkInAt,
                tint: AttendanceTint.checkIn
            )
            Rectangle()
                .fill(AppColors.separator)
                .frame(height: 0.5)
            timeRow(
                icon: "arrow.up.right.circle.fill",
                label: "Pulang",
                date: snapshot?.checkOutAt,
                tint: AppColors.red
            )
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 3)
        .background(AppColors.glass(0.65), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(AppColors.separator, lineWidth: 0.5)
        )
    }

    private func timeRow(icon: String, label: String, date: Date?, tint: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(date == nil ? AppColors.grey : tint)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(AppColors.textBody)
            Spacer(minLength: 4)
            Text(time(date))
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(date == nil ? AppColors.grey : AppColors.textTitle)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.vertical, 7)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) \(time(date))")
    }

    @ViewBuilder
    private var actionButton: some View {
        switch stage {
        case .notStarted:
            button(ClockInIntent(), title: "Absen Masuk", icon: "arrow.down.left", tint: AttendanceTint.checkInSolid)
        case .working:
            button(ClockOutIntent(), title: "Absen Pulang", icon: "arrow.up.right", tint: AttendanceTint.checkOutSolid)
        case .done:
            button(OpenAttendanceIntent(), title: "Lihat Log", icon: "list.bullet", tint: AppColors.primary)
        }
    }

    private func button<I: AppIntent>(_ intent: I, title: String, icon: String, tint: Color) -> some View {
        Button(intent: intent) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(AppColors.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(tint, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: stage.icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(stage.label)
                    .font(.system(size: 14, weight: .semibold))
            }
            .widgetAccentable()

            HStack(spacing: 10) {
                accessoryTime(icon: "arrow.down.left", date: snapshot?.checkInAt)
                accessoryTime(icon: "arrow.up.right", date: snapshot?.checkOutAt)
            }
            .font(.system(size: 13))
            .monospacedDigit()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func accessoryTime(icon: String, date: Date?) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
            Text(time(date))
        }
    }

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Image(systemName: stage.icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(time(snapshot?.checkOutAt ?? snapshot?.checkInAt))
                    .font(.system(size: 11, weight: .medium))
                    .monospacedDigit()
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(4)
        }
        .widgetAccentable()
    }
}
