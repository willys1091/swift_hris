import SwiftUI

struct AttendanceLogScreen: View {
    private enum FilterField: String, Identifiable {
        case start
        case end

        var id: String { rawValue }
    }

    @Environment(AttendanceViewModel.self) private var viewModel
    @Environment(AttendanceRequestViewModel.self) private var requestViewModel
    @Environment(LeaveRequestViewModel.self) private var leaveViewModel
    @Environment(ModuleAccessViewModel.self) private var moduleAccessViewModel

    @State private var focusedDay = Foundation.Date()
    @State private var selectedDay: Foundation.Date? = Foundation.Date()
    @State private var isListView = false
    @State private var filterStartDate: Foundation.Date?
    @State private var filterEndDate: Foundation.Date?
    @State private var activeField: FilterField?
    @State private var dayDetailBelowFold = false

    private static let dayDetailAnchor = "dayDetailAnchor"

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
            .navigationTitle(L10n.Attendance.logTitle)
            .navigationBarTitleDisplayMode(.inline)
            .plainBackButton()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation { isListView.toggle() }
                    } label: {
                        Image(systemName: isListView ? "calendar" : "list.bullet")
                            .foregroundStyle(AppColors.primaryText)
                    }
                    .accessibilityLabel(
                        isListView ? L10n.Core.a11yShowAsCalendar : L10n.Core.a11yShowAsList
                    )
                }
                // Samakan dengan tombol back: tanpa kapsul Liquid Glass agar ikon putih polos.
                .hidingSharedBackground()
            }
            .sensoryFeedback(.selection, trigger: isListView)
            .sheet(item: $activeField) { field in
                datePickerSheet(field)
            }
            .task {
                async let logs: Void = viewModel.fetchMonth(focusedDay)
                async let requests: Void = fetchRequests(focusedDay, force: true)
                async let leaves: Void = fetchLeaves(focusedDay, force: true)
                _ = await (logs, requests, leaves)
            }
            .onChange(of: focusedDay) { _, newValue in
                Task { await viewModel.fetchMonth(newValue) }
                Task { await fetchRequests(newValue) }
                Task { await fetchLeaves(newValue) }
            }
            .onChange(of: filterStartDate) { _, _ in
                Task { await fetchFilterIfComplete() }
            }
            .onChange(of: filterEndDate) { _, _ in
                Task { await fetchFilterIfComplete() }
            }
    }

    @ViewBuilder
    private var content: some View {
        if isListView {
            listView
        } else {
            calendarView
        }
    }

    private var isFilterActive: Bool {
        isListView && filterStartDate != nil && filterEndDate != nil
    }

    private var activeLogs: [AttendanceModel]? {
        if isFilterActive, let filterStartDate, let filterEndDate {
            return viewModel.logs(from: filterStartDate, to: filterEndDate)
        }
        return viewModel.logs(inMonthOf: focusedDay)
    }

    private var isActiveRangeLoading: Bool {
        if isFilterActive, let filterStartDate, let filterEndDate {
            return viewModel.isRangeLoading(from: filterStartDate, to: filterEndDate)
        }
        return viewModel.isMonthLoading(focusedDay)
    }

    private func fetchFilterIfComplete() async {
        guard let filterStartDate, let filterEndDate else { return }
        await viewModel.fetchRange(from: filterStartDate, to: filterEndDate)
    }

    private func reload(force: Bool) async {
        if isFilterActive, let filterStartDate, let filterEndDate {
            await viewModel.fetchRange(from: filterStartDate, to: filterEndDate, force: force)
        } else {
            async let logs: Void = viewModel.fetchMonth(focusedDay, force: force)
            async let requests: Void = fetchRequests(focusedDay, force: force)
            async let leaves: Void = fetchLeaves(focusedDay, force: force)
            _ = await (logs, requests, leaves)
        }
    }

    private var showsRequests: Bool {
        moduleAccessViewModel.has("attendance_request")
    }

    private func fetchRequests(_ month: Foundation.Date, force: Bool = false) async {
        guard showsRequests else { return }
        await requestViewModel.fetchMonthRequests(month, force: force)
    }

    private func requests(on day: Foundation.Date) -> [AttendanceRequestModel] {
        guard showsRequests else { return [] }
        return (requestViewModel.requests(inMonthOf: day) ?? [])
            .filter { AttendanceFormatters.isSameDay($0.requestDay, day) }
            .sorted { $0.id > $1.id }
    }

    private var showsLeaves: Bool {
        moduleAccessViewModel.has("leave_request")
    }

    private func fetchLeaves(_ month: Foundation.Date, force: Bool = false) async {
        guard showsLeaves else { return }
        await leaveViewModel.fetchMonthLeaves(month, force: force)
    }

    private func leaves(on day: Foundation.Date) -> [LeaveRequest] {
        guard showsLeaves else { return [] }
        return (leaveViewModel.leaves(inMonthOf: day) ?? [])
            .filter { leave in leave.coveredDays.contains { AttendanceFormatters.isSameDay($0, day) } }
            .sorted { $0.id > $1.id }
    }

    private var calendarFailed: Bool {
        (showsRequests && requestViewModel.monthFailed(focusedDay))
            || (showsLeaves && leaveViewModel.monthFailed(focusedDay))
    }

    private static func requestColor(_ status: String?) -> Color {
        switch status?.lowercased() {
        case "approved", "approve": Color(hex: 0x2E7D32)
        case "rejected", "reject": Color(hex: 0xD32F2F)
        case "cancelled", "canceled": AppColors.grey
        default: Color(hex: 0xF57C00)
        }
    }

    private var listView: some View {
        VStack(spacing: 0) {
            filterSection
            logsList
        }
    }

    @ViewBuilder
    private var logsList: some View {
        let cached = activeLogs
        let logs = (cached ?? []).sorted { ($0.checkInOut ?? .distantPast) > ($1.checkInOut ?? .distantPast) }
        if cached == nil && isActiveRangeLoading {
            ProgressView()
                .tint(AppColors.primaryText)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if logs.isEmpty {
            ScrollView {
                emptyState
            }
            .refreshable {
                await reload(force: true)
            }
        } else {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(logs) { item in
                        CustomCard(padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)) {
                            AttendanceLogRow(item: item)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .refreshable {
                await reload(force: true)
            }
        }
    }

    private var filterSection: some View {
        HStack(spacing: 0) {
            filterDateButton(filterStartDate, label: L10n.Attendance.startDate, field: .start)
            Text("-")
                .appFont(14, weight: .bold)
                .padding(.horizontal, 10)
            filterDateButton(filterEndDate, label: L10n.Attendance.endDate, field: .end)
            if filterStartDate != nil || filterEndDate != nil {
                Button {
                    filterStartDate = nil
                    filterEndDate = nil
                } label: {
                    Image(systemName: "xmark")
                        .appFont(16)
                        .foregroundStyle(AppColors.grey.opacity(0.5))
                        .padding(.leading, 10)
                }
                .buttonStyle(.pressable)
                .accessibilityLabel(L10n.Core.a11yClearDateFilter)
            }
        }
        .padding(EdgeInsets(top: 16, leading: 16, bottom: 12, trailing: 16))
        .frame(maxWidth: .infinity)
        .background(AppColors.surface.ignoresSafeArea(edges: .horizontal))
        .shadow(color: .black.opacity(0.03), radius: 10, y: 2)
    }

    private func filterDateButton(_ date: Foundation.Date?, label: String, field: FilterField) -> some View {
        Button {
            activeField = field
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .appFont(16)
                    .foregroundStyle(AppColors.primaryText)
                Text(date.map { AttendanceFormatters.simpleDate.string(from: $0) } ?? label)
                    .appFont(13, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .background(AppColors.background, in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.pressable)
    }

    private func datePickerSheet(_ field: FilterField) -> some View {
        DatePicker(
            field == .start ? L10n.Attendance.startDate : L10n.Attendance.endDate,
            selection: Binding(
                get: {
                    (field == .start ? filterStartDate : filterEndDate) ?? Foundation.Date()
                },
                set: { newValue in
                    if field == .start {
                        filterStartDate = newValue
                    } else {
                        filterEndDate = newValue
                    }
                    activeField = nil
                }
            ),
            in: pickerRange,
            displayedComponents: .date
        )
        .datePickerStyle(.graphical)
        .tint(AppColors.primaryText)
        .padding()
        .presentationDetents([.height(480), .large])
    }

    private var pickerRange: ClosedRange<Foundation.Date> {
        let calendar = Calendar.current
        let start = calendar.date(from: DateComponents(year: 2020, month: 1, day: 1)) ?? .distantPast
        let end = calendar.date(from: DateComponents(year: 2030, month: 12, day: 31)) ?? .distantFuture
        return start...end
    }

    private var calendarView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        AttendanceCalendarView(
                            focusedMonth: $focusedDay,
                            selectedDay: $selectedDay,
                            revision: viewModel.cacheRevision + requestViewModel.monthRevision + leaveViewModel.monthRevision,
                            markers: { day in
                                var markers: [AttendanceCalendarMarker] = []
                                if (viewModel.logs(inMonthOf: day) ?? []).contains(where: { AttendanceFormatters.isSameDay($0.logDate, day) }) {
                                    markers.append(.dot(UIColor(AppColors.primary)))
                                }
                                if let latest = requests(on: day).first {
                                    markers.append(.dot(UIColor(Self.requestColor(latest.status))))
                                }
                                if let latest = leaves(on: day).first {
                                    markers.append(.bar(UIColor(Self.requestColor(latest.status))))
                                }
                                return markers
                            }
                        )
                        if showsRequests || showsLeaves {
                            legend
                                .padding(EdgeInsets(top: 4, leading: 20, bottom: 6, trailing: 20))
                            if calendarFailed {
                                requestsFailedNote
                                    .padding(EdgeInsets(top: 4, leading: 16, bottom: 6, trailing: 16))
                            }
                        }
                    }
                    .frame(maxWidth: 400)
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        UnevenRoundedRectangle(bottomLeadingRadius: 30, bottomTrailingRadius: 30)
                            .fill(AppColors.surface)
                            .shadow(color: .black.opacity(0.04), radius: 20, y: 5)
                            .ignoresSafeArea(edges: .horizontal)
                    )
                    Color.clear
                        .frame(height: 1)
                        .id(Self.dayDetailAnchor)
                        .onGeometryChange(for: Bool.self) { geo in
                            geo.frame(in: .scrollView).minY > (geo.bounds(of: .scrollView)?.height ?? .infinity) - 80
                        } action: { belowFold in
                            dayDetailBelowFold = belowFold
                        }
                    dayDetail
                    Spacer()
                        .frame(height: 30)
                }
                .animation(.easeInOut(duration: 0.4), value: selectedDay)
            }
            .refreshable {
                await reload(force: true)
            }
            .onChange(of: selectedDay) { _, newValue in
                guard newValue != nil, dayDetailBelowFold else { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    proxy.scrollTo(Self.dayDetailAnchor, anchor: UnitPoint(x: 0.5, y: 0.6))
                }
            }
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) {
                    legendTypes
                }
                VStack(alignment: .leading, spacing: 6) {
                    legendTypes
                }
            }
            Text(L10n.Attendance.legendStatus)
                .appFont(11, weight: .semibold)
                .foregroundStyle(AppColors.textBody)
                .padding(.top, 2)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    legendItem(Self.requestColor("pending"), L10n.Core.statusPending)
                    legendItem(Self.requestColor("approved"), L10n.Core.statusApproved)
                    legendItem(Self.requestColor("rejected"), L10n.Core.statusRejected)
                    legendItem(Self.requestColor("cancelled"), L10n.Attendance.requestCancelled)
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 12) {
                        legendItem(Self.requestColor("pending"), L10n.Core.statusPending)
                        legendItem(Self.requestColor("approved"), L10n.Core.statusApproved)
                    }
                    HStack(spacing: 12) {
                        legendItem(Self.requestColor("rejected"), L10n.Core.statusRejected)
                        legendItem(Self.requestColor("cancelled"), L10n.Attendance.requestCancelled)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var legendTypes: some View {
        legendItem(AppColors.primary, L10n.Attendance.title)
        if showsRequests {
            legendItem(AppColors.textBody, L10n.AttendanceRequest.title)
        }
        if showsLeaves {
            legendItem(AppColors.textBody, L10n.Dashboard.quickLeave, bar: true)
        }
    }

    private func legendItem(_ color: Color, _ label: String, bar: Bool = false) -> some View {
        HStack(spacing: 5) {
            Capsule()
                .fill(color)
                .frame(width: bar ? 12 : 7, height: bar ? 4 : 7)
            Text(label)
                .appFont(11)
                .foregroundStyle(AppColors.textBody)
        }
    }

    @ViewBuilder
    private var dayDetail: some View {
        let dayLogs = selectedDayLogs
        let dayRequests = selectedDay.map { requests(on: $0) } ?? []
        let dayLeaves = selectedDay.map { leaves(on: $0) } ?? []
        let requestsLoading = showsRequests
            && requestViewModel.requests(inMonthOf: focusedDay) == nil
            && requestViewModel.isMonthLoading(focusedDay)
        let leavesLoading = showsLeaves
            && leaveViewModel.leaves(inMonthOf: focusedDay) == nil
            && leaveViewModel.isMonthLoading(focusedDay)
        if (viewModel.logs(inMonthOf: focusedDay) == nil && viewModel.isMonthLoading(focusedDay)) || requestsLoading || leavesLoading {
            ProgressView()
                .tint(AppColors.primaryText)
                .frame(maxWidth: .infinity)
                .padding(.top, 60)
        } else if dayLogs.isEmpty && dayRequests.isEmpty && dayLeaves.isEmpty {
            emptyState
        } else {
            VStack(spacing: 0) {
                if !dayLogs.isEmpty {
                    detailCard(dayLogs)
                }
                if !dayLeaves.isEmpty {
                    leavesCard(dayLeaves)
                }
                if !dayRequests.isEmpty {
                    requestsCard(dayRequests)
                }
            }
            .id(selectedDay)
            .transition(.opacity)
        }
    }

    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .appFont(22)
                .foregroundStyle(AppColors.white)
                .padding(12)
                .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 16))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .appFont(16, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                Text(displayDate(selectedDay))
                    .appFont(13)
                    .foregroundStyle(AppColors.textBody)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .background(AppColors.primary.opacity(0.05))
    }

    private func leavesCard(_ leaves: [LeaveRequest]) -> some View {
        VStack(spacing: 0) {
            sectionHeader(icon: "airplane.departure", title: L10n.LeaveRequest.title)
            VStack(spacing: 12) {
                ForEach(leaves) { leave in
                    NavigationLink {
                        LeaveRequestDetailScreen(request: leave)
                    } label: {
                        leaveRow(leave)
                    }
                    .buttonStyle(.pressable)
                }
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 20, trailing: 16))
        }
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.06), radius: 20, y: 8)
        .padding(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16))
    }

    private func leaveRow(_ leave: LeaveRequest) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                StatusPill(status: leave.status)
                Text(leave.leaveTypeName ?? "-")
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                Text(leavePeriod(leave))
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                if let reason = leave.reason?.trimmingCharacters(in: .whitespacesAndNewlines), !reason.isEmpty {
                    Text(reason)
                        .appFont(12)
                        .foregroundStyle(AppColors.textBody)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .appFont(13, weight: .semibold)
                .foregroundStyle(AppColors.textBody)
        }
        .padding(14)
        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 14))
        .contentShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }

    private func leavePeriod(_ leave: LeaveRequest) -> String {
        let formatter = AttendanceFormatters.simpleDate
        var text: String
        switch (leave.firstDay, leave.lastDay) {
        case let (first?, last?) where Calendar.current.isDate(first, inSameDayAs: last):
            text = formatter.string(from: first)
        case let (first?, last?):
            text = "\(formatter.string(from: first)) \u{2013} \(formatter.string(from: last))"
        default:
            text = "-"
        }
        if let days = leave.dayCount {
            text += " \u{00b7} \(L10n.LeaveRequest.daysCount(days))"
        }
        return text
    }

    private func requestsCard(_ requests: [AttendanceRequestModel]) -> some View {
        VStack(spacing: 0) {
            sectionHeader(icon: "calendar.badge.clock", title: L10n.AttendanceRequest.title)
            VStack(spacing: 12) {
                ForEach(requests) { request in
                    NavigationLink {
                        AttendanceRequestDetailScreen(request: request)
                    } label: {
                        requestRow(request)
                    }
                    .buttonStyle(.pressable)
                }
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 20, trailing: 16))
        }
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.06), radius: 20, y: 8)
        .padding(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16))
    }

    private var requestsFailedNote: some View {
        Button {
            Task { await fetchRequests(focusedDay, force: true) }
            Task { await fetchLeaves(focusedDay, force: true) }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .appFont(13)
                    .foregroundStyle(Color(light: 0x8A5200, dark: 0xFFB44D))
                Text(L10n.Attendance.calendarLoadFailed)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(AppColors.background, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.pressable)
    }

    private func requestRow(_ request: AttendanceRequestModel) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                StatusPill(status: request.status)
                Text(requestTimes(request))
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                if let reason = request.reason?.trimmingCharacters(in: .whitespacesAndNewlines), !reason.isEmpty {
                    Text(reason)
                        .appFont(12)
                        .foregroundStyle(AppColors.textBody)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .appFont(13, weight: .semibold)
                .foregroundStyle(AppColors.textBody)
        }
        .padding(14)
        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 14))
        .contentShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }

    private func requestTimes(_ request: AttendanceRequestModel) -> String {
        var parts: [String] = []
        if request.checkIn != nil {
            parts.append("\(L10n.AttendanceRequest.checkIn) \(DateFormatters.timeOnly(request.checkIn))")
        }
        if request.checkOut != nil {
            parts.append("\(L10n.AttendanceRequest.checkOut) \(DateFormatters.timeOnly(request.checkOut))")
        }
        return parts.isEmpty ? "-" : parts.joined(separator: "  \u{00b7}  ")
    }

    private var selectedDayLogs: [AttendanceModel] {
        guard let selectedDay else { return [] }
        return (viewModel.logs(inMonthOf: selectedDay) ?? [])
            .filter { AttendanceFormatters.isSameDay($0.logDate, selectedDay) }
            .sorted { ($0.checkInOut ?? .distantPast) < ($1.checkInOut ?? .distantPast) }
    }

    private func detailCard(_ logs: [AttendanceModel]) -> some View {
        VStack(spacing: 0) {
            detailHeader(logs)
            VStack(spacing: 0) {
                ForEach(Array(logs.enumerated()), id: \.offset) { index, item in
                    timelineRow(item, isLast: index == logs.count - 1)
                }
            }
            .padding(EdgeInsets(top: 20, leading: 20, bottom: 24, trailing: 20))
        }
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.06), radius: 20, y: 8)
        .padding(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16))
    }

    private func detailHeader(_ logs: [AttendanceModel]) -> some View {
        HStack(spacing: 16) {
            Image(systemName: "calendar")
                .appFont(22)
                .foregroundStyle(AppColors.white)
                .padding(12)
                .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 16))
            Text(displayDate(logs.first?.logDate))
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .background(AppColors.primary.opacity(0.05))
    }

    private func displayDate(_ date: Foundation.Date?) -> String {
        guard let date else { return L10n.Attendance.dateNotAvailable }
        return AttendanceFormatters.longDate.string(from: date)
    }

    private func timelineRow(_ item: AttendanceModel, isLast: Bool) -> some View {
        let color = item.isCheckIn ? Color(hex: 0x36B37E) : AppColors.red
        return HStack(alignment: .top, spacing: 20) {
            Circle()
                .fill(color)
                .frame(width: 16, height: 16)
                .overlay(Circle().stroke(AppColors.surface, lineWidth: 3))
                .shadow(color: color.opacity(0.3), radius: 4)
            timelineItem(title: item.isCheckIn ? L10n.Attendance.checkIn : L10n.Attendance.checkOut, item: item, color: color)
                .padding(.bottom, isLast ? 0 : 24)
        }
        .background(alignment: .topLeading) {
            if !isLast {
                Rectangle()
                    .fill(AppColors.grey.opacity(0.2))
                    .frame(width: 2)
                    .padding(.top, 16)
                    .padding(.leading, 7)
            }
        }
    }

    private func timelineItem(title: String, item: AttendanceModel, color: Color) -> some View {
        HStack(alignment: .top, spacing: 12) {
            selfieThumb(item)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .appFont(12, weight: .medium)
                    .foregroundStyle(AppColors.textBody)
                Text(item.formattedTime)
                    .appFont(17, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .padding(.top, 2)
                if let location = item.location, !location.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                            .appFont(12)
                            .foregroundStyle(AppColors.grey)
                        Text(location)
                            .appFont(11)
                            .foregroundStyle(AppColors.grey)
                            .lineLimit(1)
                    }
                    .padding(.top, 4)
                }
                if let notes = item.notes?.trimmingCharacters(in: .whitespacesAndNewlines), !notes.isEmpty {
                    AttendanceNoteView(text: notes, expandable: true)
                        .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "clock.fill")
                .appFont(16)
                .foregroundStyle(color)
                .padding(6)
                .background(color.opacity(0.1), in: Circle())
        }
    }

    @ViewBuilder
    private func selfieThumb(_ item: AttendanceModel) -> some View {
        if let selfie = item.selfie, !selfie.isEmpty {
            AsyncImage(url: URL(string: UrlHelper.photo(selfie))) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                AppColors.background
            }
            .frame(width: 48, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.background)
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "livephoto.slash")
                        .appFont(20)
                        .foregroundStyle(AppColors.grey.opacity(0.4))
                )
        }
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "calendar.badge.exclamationmark",
            color: AppColors.quickLog,
            title: L10n.Attendance.noAttendanceData,
            message: L10n.Attendance.noAttendanceHint
        )
        .padding(.top, 40)
        .padding(.bottom, 20)
    }
}
