import SwiftUI

struct AttendanceListScreen: View {
    @Environment(AttendanceViewModel.self) private var viewModel

    @State private var currentTime = Foundation.Date()

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text(AttendanceFormatters.fullDate.string(from: currentTime))
                    .appFont(14, weight: .medium)
                    .foregroundStyle(AppColors.textBody)
                Text(AttendanceFormatters.clock.string(from: currentTime))
                    .appFont(36, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.textTitle)
                    .padding(.top, 5)
                shiftCard
                    .padding(.top, 24)
                todayLog
                    .padding(.top, 24)
            }
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Attendance.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .refreshable {
            await viewModel.fetchAttendanceLogs(isRefresh: true)
        }
        .task {
            await viewModel.fetchAttendanceLogs(isRefresh: true)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                currentTime = Foundation.Date()
            }
        }
    }

    private var shiftCard: some View {
        VStack(spacing: 0) {
            Text(L10n.Attendance.shiftAction)
                .appFont(18, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
            Text(L10n.Attendance.shiftActionDescription)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
            HStack(spacing: 15) {
                NavigationLink {
                    LiveAttendanceScreen(type: "Clock In")
                } label: {
                    clockButtonLabel(L10n.Attendance.clockIn, color: Color(hex: 0x2E7D32))
                }
                .buttonStyle(.pressable)
                NavigationLink {
                    LiveAttendanceScreen(type: "Clock Out")
                } label: {
                    clockButtonLabel(L10n.Attendance.clockOut, color: Color(hex: 0xD32F2F))
                }
                .buttonStyle(.pressable)
            }
            .padding(.top, 24)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .hrisCard()
    }

    private func clockButtonLabel(_ title: String, color: Color) -> some View {
        Text(title)
            .appFont(14, weight: .semibold)
            .foregroundStyle(AppColors.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(color, in: RoundedRectangle(cornerRadius: 10))
    }

    private var todayLog: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(L10n.Attendance.todaysLog)
                    .appFont(18, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                Spacer()
                NavigationLink {
                    AttendanceLogScreen()
                } label: {
                    Text(L10n.Common.seeAll)
                        .appFont(14, weight: .medium)
                        .foregroundStyle(AppColors.primaryText)
                }
                .buttonStyle(.pressable)
            }
            logContent
                .padding(.top, 16)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .hrisCard()
    }

    @ViewBuilder
    private var logContent: some View {
        if viewModel.isLoading && viewModel.attendanceList.isEmpty {
            ProgressView()
                .tint(AppColors.primaryText)
                .padding(20)
                .frame(maxWidth: .infinity)
        } else if todayLogs.isEmpty {
            emptyToday
        } else {
            VStack(spacing: 12) {
                ForEach(todayLogs) { item in
                    AttendanceLogRow(item: item, compact: true)
                        .padding(12)
                        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var emptyToday: some View {
        EmptyStateRow(
            icon: "clock.arrow.circlepath",
            color: AppColors.quickLog,
            title: L10n.Attendance.noLogsToday,
            hint: L10n.Attendance.noLogsTodayHint
        )
        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 12))
    }

    private var todayLogs: [AttendanceModel] {
        viewModel.attendanceList
            .filter { AttendanceFormatters.isSameDay($0.logDate, currentTime) }
            .sorted { ($0.checkInOut ?? .distantPast) > ($1.checkInOut ?? .distantPast) }
    }
}
