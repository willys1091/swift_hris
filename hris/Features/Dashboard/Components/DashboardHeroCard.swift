import Combine
import SwiftUI

struct DashboardHeroCard: View {
    let showsAttendance: Bool

    @Environment(AttendanceViewModel.self) private var viewModel
    @Environment(AccountViewModel.self) private var accountViewModel
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme

    @State private var dayKey = AttendanceWidgetStore.dateKey()

    private static let clockInColor = Color(hex: 0x2E7D32)
    private static let clockOutColor = Color(hex: 0xD32F2F)
    private static let onTimeColor = Color(hex: 0x86E3B0)
    private static let lateColor = Color(hex: 0xFFA9A2)
    private static let warnColor = Color(hex: 0xFFC56B)

    private struct RingContent {
        var progress: Double
        var value: String?
        var icon: String?
        var caption: String
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                identity
                Spacer(minLength: 0)
                if showsAttendance {
                    TimelineView(.periodic(from: .now, by: 30)) { context in
                        ring(ringContent(currentToday, now: context.date))
                    }
                }
            }
            if showsAttendance {
                Rectangle()
                    .fill(AppColors.heroLine)
                    .frame(height: 1)
                    .padding(.top, 14)
                    .padding(.bottom, 12)
                attendanceArea
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(colorScheme == .dark ? 0.07 : 0), lineWidth: 1)
        )
        .shadow(color: AppColors.heroMid.opacity(colorScheme == .dark ? 0 : 0.35), radius: 20, x: 0, y: 8)
        .task(id: dayKey) {
            guard showsAttendance else { return }
            await viewModel.fetchToday()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            refreshDay()
            guard showsAttendance else { return }
            Task { await viewModel.fetchToday() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
            refreshDay()
        }
    }

    private var currentToday: AttendanceToday? {
        guard let today = viewModel.todaySummary, today.dateKey == dayKey else { return nil }
        return today
    }

    private func refreshDay() {
        let key = AttendanceWidgetStore.dateKey()
        if key != dayKey {
            dayKey = key
        }
    }

    // MARK: Identity

    private var identity: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: greetingIcon)
                    .appFont(13, weight: .semibold)
                ViewThatFits(in: .horizontal) {
                    Text("\(greeting) \u{00b7} \(dateText("EEEE, d MMM"))")
                    Text("\(greeting) \u{00b7} \(dateText("EEE, d MMM"))")
                    Text(greeting)
                }
                .appFont(13)
                .lineLimit(1)
            }
            .foregroundStyle(Color.white.opacity(0.8))
            Text(name)
                .appFont(22, weight: .bold)
                .foregroundStyle(Color.white)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            if let jobLine {
                Text(jobLine)
                    .appFont(13)
                    .foregroundStyle(AppColors.heroSoft)
                    .lineLimit(2)
            }
        }
    }

    private var name: String {
        let profileName = accountViewModel.userProfile?.basic?.name
        return profileName ?? authViewModel.currentUser?.name ?? ""
    }

    private var jobLine: String? {
        let job = accountViewModel.userProfile?.job
        let parts = [job?.departmentName, job?.designationName]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " \u{00b7} ")
    }

    private var hour: Int {
        Calendar.current.component(.hour, from: Foundation.Date())
    }

    private var greeting: String {
        switch hour {
        case 5..<12: L10n.Common.greetingMorning
        case 12..<15: L10n.Common.greetingAfternoon
        case 15..<18: L10n.Common.greetingEvening
        default: L10n.Common.greetingNight
        }
    }

    private var greetingIcon: String {
        switch hour {
        case 5..<12: "sun.max"
        case 12..<15: "sun.max.fill"
        case 15..<18: "sun.haze"
        default: "moon.stars"
        }
    }

    private func dateText(_ format: String) -> String {
        let date = AttendanceFormatters.apiDate.date(from: currentToday?.branchDate ?? dayKey) ?? Foundation.Date()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = format
        return formatter.string(from: date)
    }

    // MARK: Ring

    private func ring(_ content: RingContent) -> some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.14), lineWidth: 7)
            Circle()
                .trim(from: 0, to: content.progress)
                .stroke(AppColors.heroRing, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                if let icon = content.icon {
                    Image(systemName: icon)
                        .appFont(20, weight: .semibold)
                        .foregroundStyle(Color.white)
                }
                if let value = content.value {
                    Text(value)
                        .appFont(17, weight: .heavy)
                        .monospacedDigit()
                        .foregroundStyle(Color.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Text(content.caption)
                    .appFont(8, weight: .semibold)
                    .tracking(0.4)
                    .foregroundStyle(AppColors.heroSoft)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .padding(.horizontal, 12)
        }
        .frame(width: 88, height: 88)
        .animation(.easeOut(duration: 0.6), value: content.progress)
        .redacted(reason: currentToday == nil ? .placeholder : [])
        .accessibilityElement(children: .combine)
    }

    private func ringContent(_ today: AttendanceToday?, now: Foundation.Date) -> RingContent {
        guard let today else {
            return RingContent(progress: 0, value: "--:--", caption: L10n.Dashboard.ringShiftStarts)
        }
        let shift = shiftMinutes(today)
        switch today.stage {
        case .working:
            let elapsed = max(0, Int(now.timeIntervalSince(today.checkInAt ?? now) / 60))
            let progress = shift.map { min(1, Double(elapsed) / Double($0)) } ?? 0
            let caption = shift.map { L10n.Dashboard.ringOfHours(($0 + 30) / 60) } ?? L10n.Dashboard.ringWorking
            return RingContent(progress: progress, value: L10n.Dashboard.duration(elapsed), caption: caption)
        case .done:
            var worked = 0
            if let start = today.checkInAt, let end = today.checkOutAt {
                worked = max(0, Int(end.timeIntervalSince(start) / 60))
            }
            return RingContent(progress: 1, value: L10n.Dashboard.duration(worked), caption: L10n.Dashboard.ringTotal)
        case .notStarted:
            switch today.offReason {
            case .leave:
                return RingContent(progress: 0, icon: "airplane.departure", caption: L10n.Dashboard.ringOnLeave)
            case .scheduled:
                return RingContent(progress: 0, icon: "moon.zzz", caption: L10n.Dashboard.ringDayOff)
            case .holiday:
                return RingContent(progress: 0, icon: "calendar", caption: L10n.Dashboard.ringHoliday)
            case .weekend:
                return RingContent(progress: 0, icon: "sun.max", caption: L10n.Dashboard.ringWeekend)
            case nil:
                let start = today.shiftStart.map { String($0.prefix(5)) } ?? "--:--"
                return RingContent(progress: 0, value: start, caption: L10n.Dashboard.ringShiftStarts)
            }
        }
    }

    private func shiftMinutes(_ today: AttendanceToday) -> Int? {
        guard let start = minutesOfDay(today.shiftStart), let end = minutesOfDay(today.shiftEnd) else { return nil }
        let length = end > start ? end - start : end + 1440 - start
        return length > 0 ? length : nil
    }

    private func minutesOfDay(_ text: String?) -> Int? {
        guard let text else { return nil }
        let parts = text.split(separator: ":")
        guard parts.count >= 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return nil }
        return h * 60 + m
    }

    // MARK: Attendance

    @ViewBuilder
    private var attendanceArea: some View {
        if let today = currentToday {
            VStack(alignment: .leading, spacing: 12) {
                content(today)
                if viewModel.todayFailed {
                    failure
                }
            }
        } else if viewModel.todayFailed {
            failure
        } else {
            content(.placeholder(dayKey))
                .redacted(reason: .placeholder)
                .allowsHitTesting(false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L10n.Dashboard.todayLoading)
        }
    }

    private func content(_ today: AttendanceToday) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let shift = shiftText(today) {
                HStack(spacing: 5) {
                    Image(systemName: "clock")
                        .appFont(11, weight: .semibold)
                    Text(shift)
                        .appFont(12, weight: .semibold)
                        .lineLimit(1)
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.1), in: Capsule())
                .overlay(Capsule().stroke(AppColors.heroLine, lineWidth: 1))
            }
            HStack(spacing: 10) {
                timeTile(
                    L10n.Dashboard.todayIn,
                    time: today.clockText(today.checkInAt),
                    filled: today.checkInAt != nil,
                    note: arrivalNote(today)
                )
                timeTile(
                    L10n.Dashboard.todayOut,
                    time: today.clockText(today.checkOutAt),
                    filled: today.checkOutAt != nil,
                    note: today.stage == .working ? (L10n.Dashboard.todayNotYet, AppColors.heroSoft) : nil
                )
            }
            action(today)
        }
    }

    private func shiftText(_ today: AttendanceToday) -> String? {
        guard !(today.isDayOff && today.stage == .notStarted),
              let name = today.shiftName, !name.isEmpty else { return nil }
        guard let start = today.shiftStart, let end = today.shiftEnd else { return name }
        return "\(name) \u{00b7} \(start)\u{2013}\(end)"
    }

    private func arrivalNote(_ today: AttendanceToday) -> (String, Color)? {
        guard today.checkInAt != nil else { return nil }
        if today.lateMinutes > 0 {
            return (L10n.Dashboard.todayLate(today.lateMinutes), Self.lateColor)
        }
        return (L10n.Dashboard.todayOnTime, Self.onTimeColor)
    }

    private func timeTile(_ title: String, time: String, filled: Bool, note: (String, Color)?) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .appFont(12, weight: .medium)
                .foregroundStyle(AppColors.heroSoft)
            Text(time)
                .appFont(22, weight: .bold)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Color.white.opacity(filled ? 1 : 0.45))
            if let note {
                Text(note.0)
                    .appFont(11, weight: .semibold)
                    .foregroundStyle(note.1)
                    .lineLimit(2)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func action(_ today: AttendanceToday) -> some View {
        switch today.stage {
        case .notStarted:
            NavigationLink {
                LiveAttendanceScreen(type: "Clock In")
            } label: {
                primaryLabel(L10n.Attendance.clockIn, icon: "arrow.right.circle.fill", color: Self.clockInColor)
            }
            .buttonStyle(.pressable)
        case .working:
            NavigationLink {
                LiveAttendanceScreen(type: "Clock Out")
            } label: {
                primaryLabel(L10n.Attendance.clockOut, icon: "arrow.left.circle.fill", color: Self.clockOutColor)
            }
            .buttonStyle(.pressable)
        case .done:
            NavigationLink {
                AttendanceLogScreen()
            } label: {
                Text(L10n.Dashboard.viewHistory)
                    .appFont(15, weight: .semibold)
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.35), lineWidth: 1)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.pressable)
        }
    }

    private func primaryLabel(_ title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .appFont(17, weight: .semibold)
            Text(title)
                .appFont(15, weight: .semibold)
        }
        .foregroundStyle(Color.white)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 48)
        .background(color, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: color.opacity(0.45), radius: 10, x: 0, y: 5)
    }

    private var failure: some View {
        Button {
            Task { await viewModel.fetchToday() }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle")
                    .appFont(16)
                    .foregroundStyle(Self.warnColor)
                Text(L10n.Dashboard.todayLoadFailed)
                    .appFont(13)
                    .foregroundStyle(Color.white.opacity(0.85))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if viewModel.isLoadingToday {
                    ProgressView()
                        .controlSize(.small)
                        .tint(Color.white)
                } else {
                    Text(L10n.Common.retry)
                        .appFont(13, weight: .semibold)
                        .foregroundStyle(Color.white)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.pressable)
        .disabled(viewModel.isLoadingToday)
    }

    // MARK: Background

    private var background: some View {
        ZStack(alignment: .topTrailing) {
            LinearGradient(
                stops: [
                    .init(color: AppColors.heroTop, location: 0),
                    .init(color: AppColors.heroMid, location: 0.6),
                    .init(color: AppColors.heroBottom, location: 1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [AppColors.heroGlow.opacity(colorScheme == .dark ? 0.3 : 0.45), AppColors.heroGlow.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: 110
            )
            .frame(width: 220, height: 220)
            .offset(x: 60, y: -70)
        }
    }
}
