import SwiftUI
import UIKit
import PhotosUI

struct LeaveRequestFormScreen: View {
    private enum DateField: String, Identifiable {
        case start
        case end

        var id: String { rawValue }
    }

    private static let balanceColors: [Color] = [
        Color(hex: 0x5E8BFF),
        Color(hex: 0xFF8B3D),
        Color(hex: 0x36B37E),
        Color(hex: 0x8B5CF6),
        Color(hex: 0xE84393),
        Color(hex: 0x00B8D9)
    ]

    private static let balanceIcons = [
        "calendar",
        "heart.fill",
        "tree.fill",
        "airplane.departure",
        "figure.and.child.holdinghands",
        "ellipsis"
    ]

    private static let displayDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()

    private static let apiDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    @Environment(LeaveRequestViewModel.self) private var viewModel
    @Environment(LeaveTypeViewModel.self) private var leaveTypeViewModel
    @Environment(LeaveBalanceViewModel.self) private var leaveBalanceViewModel
    @Environment(AccountViewModel.self) private var accountViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedLeaveType: LeaveType?
    @State private var selectedSubstitute: Substitute?
    @State private var startDate: Foundation.Date? = Foundation.Date()
    @State private var endDate: Foundation.Date? = Foundation.Date()
    @State private var attachmentData: Foundation.Data?
    @State private var attachmentName: String?
    @State private var reason = ""
    @State private var activeDateField: DateField?
    @State private var showLeaveTypeSheet = false
    @State private var showSubstituteSheet = false
    @State private var showSourcePicker = false
    @State private var pendingAttachmentSource: AttachmentSource?
    @State private var showCameraPicker = false
    @State private var showPhotosPicker = false
    @State private var photosItem: PhotosPickerItem?
    @State private var showSuccess = false
    @State private var snackbarMessage = ""
    @State private var snackbarType = SnackbarType.error
    @State private var showSnackbar = false
    @State private var showErrors = false
    @State private var scrollTarget: Field?
    @State private var preview: LeavePreview?
    @State private var isPreviewLoading = false

    var body: some View {
        ZStack {
            ScrollViewReader { proxy in
                ScrollView {
                    formContent
                        .padding(16)
                }
                .onChange(of: scrollTarget) { _, target in
                    guard let target else { return }
                    withAnimation(.easeOut(duration: 0.3)) { proxy.scrollTo(target, anchor: .top) }
                    scrollTarget = nil
                }
            }
            if viewModel.isLoading {
                ProgressView()
                    .controlSize(.large)
                    .tint(AppColors.primaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial)
            }
        }
        .background(AppColors.background)
        .navigationTitle(L10n.LeaveRequest.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .safeAreaInset(edge: .bottom) {
            FormSubmitBar(label: L10n.LeaveRequest.sendRequest, isLoading: viewModel.isLoading) {
                submit()
            }
        }
        .sheet(item: $activeDateField) { field in
            datePickerSheet(field)
        }
        .sheet(isPresented: $showSubstituteSheet) {
            SubstitutePickerSheet(selected: $selectedSubstitute)
        }
        .sheet(isPresented: $showSourcePicker, onDismiss: {
            // Dijalankan setelah sheet tertutup agar tidak bentrok dengan modal berikutnya.
            defer { pendingAttachmentSource = nil }
            switch pendingAttachmentSource {
            case .camera: showCameraPicker = true
            case .gallery: showPhotosPicker = true
            default: break
            }
        }) {
            AttachmentSourceSheet(
                title: L10n.LeaveRequest.selectSource,
                options: [
                    (source: .camera, icon: "camera.fill", label: L10n.LeaveRequest.sourceCamera),
                    (source: .gallery, icon: "photo.on.rectangle", label: L10n.LeaveRequest.sourceGallery),
                ],
                selection: $pendingAttachmentSource
            )
        }
        .sheet(isPresented: $showCameraPicker) {
            ImagePickerView(onImagePicked: handleImage)
                .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showPhotosPicker, selection: $photosItem, matching: .images)
        .onChange(of: photosItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Foundation.Data.self),
                   let image = UIImage(data: data) {
                    handleImage(image)
                }
                photosItem = nil
            }
        }
        .successDialog(
            isPresented: $showSuccess,
            message: L10n.LeaveRequest.submitSuccessMessage,
            onPressed: { dismiss() }
        )
        .customSnackbar(message: snackbarMessage, type: snackbarType, isPresented: $showSnackbar)
        .task {
            await leaveTypeViewModel.fetchAllLeaveTypes()
        }
        .task {
            await leaveBalanceViewModel.fetchLeaveBalances()
        }
        .task {
            await viewModel.fetchSubstitutes()
        }
        .task(id: previewKey) {
            await loadPreview()
        }
    }

    private var formContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            balanceSection
            CustomLabel(label: L10n.LeaveRequest.labelLeaveType)
                .id(Field.leaveType)
                .padding(.top, 24)
            leaveTypeDropdown
                .padding(.top, 8)
            FieldErrorText(message: error(for: .leaveType))
            if selectedLeaveType != nil {
                leaveTypeInfo
                    .padding(.top, 8)
            }
            CustomLabel(label: L10n.LeaveRequest.labelLeaveDate)
                .id(Field.dates)
                .padding(.top, 16)
            HStack(spacing: 12) {
                dateField(L10n.LeaveRequest.startDate, date: startDate, field: .start)
                dateField(L10n.LeaveRequest.endDate, date: endDate, field: .end)
            }
            .padding(.top, 8)
            FieldErrorText(message: error(for: .dates))
            previewCard
            CustomLabel(label: L10n.LeaveRequest.labelSubstitute)
                .id(Field.substitute)
                .padding(.top, 16)
            substituteField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .substitute))
            CustomLabel(label: "\(L10n.LeaveRequest.attachment)\(isAttachmentRequired ? " *" : "")")
                .id(Field.attachment)
                .padding(.top, 16)
            attachmentField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .attachment))
            CustomLabel(label: L10n.LeaveRequest.labelNotesReason)
                .id(Field.reason)
                .padding(.top, 16)
            reasonField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .reason))
        }
        .padding(.bottom, 8)
    }

    private enum Field: CaseIterable {
        case leaveType, dates, substitute, attachment, reason
    }

    private func focusFirstError() {
        scrollTarget = Field.allCases.first { error(for: $0) != nil }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        AccessibilityNotification.Announcement(L10n.Common.fixHighlightedFields).post()
    }

    private func error(for field: Field) -> String? {
        guard showErrors else { return nil }
        switch field {
        case .leaveType:
            return selectedLeaveType == nil ? L10n.LeaveRequest.validationLeaveType : nil
        case .dates:
            if startDate == nil { return L10n.LeaveRequest.validationStartDate }
            if endDate == nil { return L10n.LeaveRequest.validationEndDate }
            if let type = selectedLeaveType, type.hasMaxDays, requestedDays > type.maxRequestDays {
                return L10n.LeaveRequest.maxDaysForType(type.maxRequestDays, type.name, type.isWorkingMaxDays)
            }
            return nil
        case .substitute:
            return selectedSubstitute == nil ? L10n.LeaveRequest.validationSubstitute : nil
        case .attachment:
            return isAttachmentRequired && attachmentData == nil ? L10n.LeaveRequest.validationAttachment : nil
        case .reason:
            return reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? L10n.LeaveRequest.validationReason : nil
        }
    }

    private func dateHasError(_ field: DateField) -> Bool {
        guard error(for: .dates) != nil else { return false }
        switch field {
        case .start: return startDate == nil
        case .end: return startDate != nil
        }
    }

    // Weekend + hari libur cabang dari meta /leave-type, dipakai untuk batas maks hari
    // per pengajuan bertipe hari kerja.
    private var workingCalendar: LeaveWorkingCalendar {
        LeaveWorkingCalendar(
            weekendDays: leaveTypeViewModel.weekendDays,
            holidays: leaveTypeViewModel.holidays
        )
    }

    private var requestedDays: Int {
        guard let startDate, let endDate else { return 0 }
        return workingCalendar.requestedDays(
            from: startDate,
            to: endDate,
            isWorking: selectedLeaveType?.isWorkingMaxDays ?? false
        )
    }

    private var previewKey: String? {
        guard let type = selectedLeaveType, let startDate, let endDate, startDate <= endDate else { return nil }
        return "\(type.id)|\(Self.apiDate.string(from: startDate))|\(Self.apiDate.string(from: endDate))"
    }

    private func loadPreview() async {
        guard let type = selectedLeaveType, let startDate, let endDate, previewKey != nil else {
            preview = nil
            return
        }
        isPreviewLoading = true
        let result = await viewModel.preview(
            typeId: type.id,
            startDate: Self.apiDate.string(from: startDate),
            endDate: Self.apiDate.string(from: endDate)
        )
        guard !Task.isCancelled else { return }
        preview = result
        isPreviewLoading = false
    }

    @ViewBuilder
    private var previewCard: some View {
        if previewKey != nil {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: "calendar.badge.checkmark")
                        .appFont(17, weight: .semibold)
                        .foregroundStyle(AppColors.primaryText)
                        .frame(width: 38, height: 38)
                        .background(AppColors.primary.opacity(colorScheme == .dark ? 0.22 : 0.1), in: RoundedRectangle(cornerRadius: 11))
                    VStack(alignment: .leading, spacing: 2) {
                        if let preview {
                            Text(L10n.LeaveRequest.workingDays(preview.effectiveDays))
                                .appFont(15, weight: .bold)
                                .monospacedDigit()
                                .foregroundStyle(AppColors.textTitle)
                            Text(L10n.LeaveRequest.offDaysExcluded)
                                .appFont(11)
                                .foregroundStyle(AppColors.textBody)
                        } else {
                            Text(L10n.LeaveRequest.previewCalculating)
                                .appFont(13, weight: .medium)
                                .foregroundStyle(AppColors.textBody)
                        }
                    }
                    Spacer(minLength: 0)
                    if isPreviewLoading {
                        ProgressView().controlSize(.small)
                    }
                }
                if let preview, preview.tracksBalance, let remaining = preview.remaining, let after = preview.remainingAfter {
                    Divider()
                    Text(L10n.LeaveRequest.balanceAfter(remaining, after))
                        .appFont(12, weight: .semibold)
                        .monospacedDigit()
                        .foregroundStyle(after < 0 ? AppColors.red : AppColors.textTitle)
                }
                if let warning = preview?.warning, !warning.isEmpty {
                    Label(warning, systemImage: "exclamationmark.triangle.fill")
                        .appFont(11, weight: .medium)
                        .foregroundStyle(AppColors.orange)
                }
            }
            .padding(12)
            .hrisCard(cornerRadius: 14)
            .padding(.top, 10)
            .accessibilityElement(children: .combine)
        }
    }

    private var isAttachmentRequired: Bool {
        selectedLeaveType?.requireAttachment ?? false
    }

    @ViewBuilder
    private var balanceSection: some View {
        if leaveBalanceViewModel.isLoading && leaveBalanceViewModel.balanceList.isEmpty {
            HStack(spacing: 12) {
                balanceShimmer
                balanceShimmer
            }
        } else if !leaveBalanceViewModel.balanceList.isEmpty {
            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())],
                spacing: 12
            ) {
                ForEach(leaveBalanceViewModel.balanceList.indices, id: \.self) { index in
                    balanceCard(
                        leaveBalanceViewModel.balanceList[index],
                        color: Self.balanceColors[index % Self.balanceColors.count],
                        icon: Self.balanceIcons[index % Self.balanceIcons.count]
                    )
                }
            }
        }
    }

    private func balanceCard(_ item: LeaveBalanceResponse, color: Color, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .appFont(17, weight: .semibold)
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 2) {
                Text(item.leaveTypeName)
                    .appFont(12, weight: .semibold)
                    .foregroundStyle(AppColors.textBody)
                    .lineLimit(1)
                Text(L10n.LeaveRequest.balanceDays(item.remainingDays, item.allocatedDays))
                    .appFont(16, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .hrisCard(cornerRadius: 14)
        .accessibilityElement(children: .combine)
    }

    private var balanceShimmer: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.border, lineWidth: 1))
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .redacted(reason: .placeholder)
    }

    private var leaveTypeDropdown: some View {
        Button {
            showLeaveTypeSheet = true
        } label: {
            HStack {
                Text(dropdownTitle)
                    .appFont(14)
                    .foregroundStyle(selectedLeaveType == nil ? AppColors.grey : AppColors.textTitle)
                Spacer()
                if leaveTypeViewModel.isLoading {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Image(systemName: "chevron.up.chevron.down")
                        .appFont(13, weight: .semibold)
                        .foregroundStyle(AppColors.primaryText)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: error(for: .leaveType) != nil)
        }
        .buttonStyle(.pressable)
        .disabled(leaveTypeViewModel.isLoading)
        .sheet(isPresented: $showLeaveTypeSheet) {
            LeaveTypePickerSheet(selected: $selectedLeaveType) { type in
                onLeaveTypeChanged(type)
            }
        }
    }

    private var dropdownTitle: String {
        if let selectedLeaveType { return selectedLeaveType.name }
        return leaveTypeViewModel.isLoading
            ? L10n.LeaveRequest.loadingLeaveTypes
            : L10n.LeaveRequest.selectLeaveTypePlaceholder
    }

    @ViewBuilder
    private var leaveTypeInfo: some View {
        if let type = selectedLeaveType {
            let infos = infoTexts(type)
            if !infos.isEmpty {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .appFont(16)
                        .foregroundStyle(AppColors.primaryText)
                    Text(infos.joined(separator: "  •  "))
                        .appFont(11, weight: .medium)
                        .foregroundStyle(AppColors.primary.opacity(0.9))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .background(AppColors.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppColors.primary.opacity(0.15)))
            }
        }
    }

    private func infoTexts(_ type: LeaveType) -> [String] {
        var infos: [String] = []
        if type.hasAdvanceNotice {
            infos.append(L10n.LeaveRequest.advanceNotice(type.advanceNoticeDays, type.isWorkingNotice))
        }
        if type.hasMaxDays {
            infos.append(L10n.LeaveRequest.maxDaysPerRequest(type.maxRequestDays, type.isWorkingMaxDays))
        }
        if type.hasValidRange {
            var parts: [String] = []
            if type.validBeforeDays > 0 { parts.append(L10n.LeaveRequest.validBeforeShort(type.validBeforeDays)) }
            if type.validAfterDays > 0 { parts.append(L10n.LeaveRequest.validAfterShort(type.validAfterDays)) }
            infos.append(L10n.LeaveRequest.validEventDate(parts.joined(separator: " & ")))
        }
        if type.requireAttachment {
            infos.append(L10n.LeaveRequest.attachmentRequiredInfo)
        }
        return infos
    }

    private func dateField(_ label: String, date: Foundation.Date?, field: DateField) -> some View {
        Button {
            if selectedLeaveType == nil {
                showToast(L10n.LeaveRequest.validationLeaveTypeFirst)
            } else {
                activeDateField = field
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(label)
                        .appFont(10)
                        .foregroundStyle(AppColors.grey)
                    Text(date.map { Self.displayDate.string(from: $0) } ?? L10n.LeaveRequest.selectDatePlaceholder)
                        .appFont(14, weight: .semibold)
                        .foregroundStyle(date == nil ? AppColors.grey : AppColors.textTitle)
                }
                Spacer()
                Image(systemName: "calendar")
                    .appFont(20)
                    .foregroundStyle(AppColors.primaryText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: dateHasError(field))
        }
        .buttonStyle(.pressable)
    }

    private func datePickerSheet(_ field: DateField) -> some View {
        let isStart = field == .start
        let firstDate = isStart ? getFirstDate() : (startDate ?? getFirstDate())
        let lastDate = getLastDate(isEndDate: !isStart)
        let lower = min(firstDate, lastDate)
        let upper = max(firstDate, lastDate)
        var initialDate = isStart ? (startDate ?? Foundation.Date()) : (endDate ?? startDate ?? Foundation.Date())
        if initialDate < lower { initialDate = lower }
        if initialDate > upper { initialDate = upper }
        return VStack(spacing: 12) {
            DatePicker(
                isStart ? L10n.LeaveRequest.startDate : L10n.LeaveRequest.endDate,
                selection: Binding(
                    get: { initialDate },
                    set: { commitDate($0, field: field) }
                ),
                in: lower...upper,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .tint(AppColors.primaryText)
            // Mengetuk tanggal yang sudah tertanda tidak memicu set di atas karena
            // nilainya tidak berubah. Tanpa tombol ini tanggal selesai tidak bisa
            // sama dengan tanggal mulai (kalender selesai dibuka di tanggal mulai),
            // dan hari ini tidak bisa dipilih sebagai tanggal mulai.
            CustomButton(label: L10n.Common.done) {
                commitDate(initialDate, field: field)
            }
        }
        .padding()
        .presentationDetents([.height(560), .large])
    }

    private func commitDate(_ picked: Foundation.Date, field: DateField) {
        if field == .start {
            startDate = picked
            if let end = endDate {
                // Dibandingkan per tanggal (jam diabaikan) terhadap batas baru.
                let calendar = Calendar(identifier: .gregorian)
                let maxLast = getLastDate(isEndDate: true)
                if calendar.compare(end, to: picked, toGranularity: .day) == .orderedAscending
                    || calendar.compare(end, to: maxLast, toGranularity: .day) == .orderedDescending {
                    endDate = nil
                }
            }
        } else {
            endDate = picked
        }
        activeDateField = nil
    }

    private var substituteField: some View {
        Button {
            showSubstituteSheet = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .appFont(20)
                    .foregroundStyle(AppColors.primaryText)
                substituteValue
                Spacer()
                Image(systemName: "chevron.down")
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.primaryText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: error(for: .substitute) != nil)
        }
        .buttonStyle(.pressable)
    }

    @ViewBuilder
    private var substituteValue: some View {
        if let substitute = selectedSubstitute {
            VStack(alignment: .leading, spacing: 2) {
                Text(substitute.name)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                if let designation = substitute.designation {
                    Text("\(designation) • \(substitute.department ?? "-")")
                        .appFont(11)
                        .foregroundStyle(AppColors.textBody)
                }
            }
        } else {
            Text(L10n.LeaveRequest.selectSubstitute)
                .appFont(14)
                .foregroundStyle(AppColors.grey)
        }
    }

    private var attachmentField: some View {
        Button {
            showSourcePicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "paperclip")
                    .appFont(20)
                    .foregroundStyle(isAttachmentRequired ? AppColors.red : AppColors.primary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(attachmentName ?? L10n.LeaveRequest.noFileChosen)
                        .appFont(12, weight: .semibold)
                        .foregroundStyle(attachmentName != nil ? AppColors.primary : AppColors.grey)
                        .lineLimit(1)
                    Text(isAttachmentRequired ? L10n.LeaveRequest.attachmentHintRequired : L10n.LeaveRequest.attachmentHint)
                        .appFont(10)
                        .foregroundStyle(isAttachmentRequired ? AppColors.red : AppColors.grey)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(AppColors.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: error(for: .attachment) != nil)
        }
        .buttonStyle(.pressable)
    }

    private var reasonField: some View {
        TextField(L10n.LeaveRequest.reasonPlaceholder, text: $reason, axis: .vertical)
            .appFont(14)
            .lineLimit(4, reservesSpace: true)
            .padding(12)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: error(for: .reason) != nil)
    }

    private func onLeaveTypeChanged(_ type: LeaveType?) {
        selectedLeaveType = type
        startDate = nil
        endDate = nil
        attachmentData = nil
        attachmentName = nil
    }

    private func getUserBirthday() -> Foundation.Date? {
        guard let birthStr = accountViewModel.userProfile?.personal?.birthDate, !birthStr.isEmpty else {
            return nil
        }
        guard let parsed = DateFormatters.parse(birthStr) else { return nil }
        let now = Foundation.Date()
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month, .day], from: parsed)
        let year = calendar.component(.year, from: now)
        guard var birthday = calendar.date(from: DateComponents(year: year, month: components.month, day: components.day)) else {
            return nil
        }
        if birthday < now.addingTimeInterval(-30 * 86400) {
            birthday = calendar.date(from: DateComponents(year: year + 1, month: components.month, day: components.day)) ?? birthday
        }
        return birthday
    }

    private func getFirstDate() -> Foundation.Date {
        let now = Foundation.Date()
        let calendar = Calendar.current
        let lastYearStart = calendar.date(
            from: DateComponents(year: calendar.component(.year, from: now) - 1, month: 1, day: 1)
        ) ?? now
        guard let type = selectedLeaveType else { return lastYearStart }
        if type.hasAdvanceNotice {
            if type.isWorkingNotice {
                return addWorkingDays(from: now, days: type.advanceNoticeDays, calendar: calendar)
            }
            return calendar.date(byAdding: .day, value: type.advanceNoticeDays, to: now) ?? now
        }
        if type.hasValidRange {
            if let birthday = getUserBirthday(), type.validBeforeDays > 0 {
                return calendar.date(byAdding: .day, value: -type.validBeforeDays, to: birthday) ?? birthday
            }
        }
        return lastYearStart
    }

    private static let weekdayNames = [
        "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"
    ]

    // Mengikuti algoritma addWorkingDays di Laravel: lewati hari weekend cabang saat
    // menghitung batas minimal pemberitahuan. Hari libur sengaja tidak diperhitungkan.
    private func addWorkingDays(from start: Foundation.Date, days: Int, calendar: Calendar) -> Foundation.Date {
        let weekends = Set(leaveTypeViewModel.weekendDays.map { $0.lowercased() })
        if weekends.count >= 7 {
            return calendar.date(byAdding: .day, value: days, to: start) ?? start
        }
        var date = start
        var added = 0
        while added < days {
            date = calendar.date(byAdding: .day, value: 1, to: date) ?? date
            let weekday = calendar.component(.weekday, from: date)
            if !weekends.contains(Self.weekdayNames[weekday - 1]) {
                added += 1
            }
        }
        return date
    }

    private func getLastDate(isEndDate: Bool = false) -> Foundation.Date {
        let calendar = Calendar.current
        let year2030 = calendar.date(from: DateComponents(year: 2030, month: 1, day: 1)) ?? .distantFuture
        guard let type = selectedLeaveType else { return year2030 }
        if type.hasValidRange {
            if let birthday = getUserBirthday(), type.validAfterDays > 0 {
                return calendar.date(byAdding: .day, value: type.validAfterDays, to: birthday) ?? birthday
            }
        }
        if isEndDate, let startDate, type.hasMaxDays {
            // Kalender: mulai + (N − 1) hari; hari kerja: hari kerja ke-N sejak mulai.
            return workingCalendar.maxEndDate(
                from: startDate,
                maxDays: type.maxRequestDays,
                isWorking: type.isWorkingMaxDays
            )
        }
        return year2030
    }

    private func handleImage(_ image: UIImage) {
        guard let data = image.uploadData() else { return }
        attachmentData = data
        let name = "attachment_\(Int(Foundation.Date().timeIntervalSince1970)).jpg"
        attachmentName = name
        showToast(L10n.LeaveRequest.fileSelected(name), type: .success)
    }

    private func showToast(_ message: String, type: SnackbarType = .error) {
        snackbarMessage = message
        snackbarType = type
        showSnackbar = true
    }

    private func submit() {
        showErrors = true
        guard let type = selectedLeaveType,
              let startDate,
              let endDate,
              let substitute = selectedSubstitute,
              Field.allCases.allSatisfy({ error(for: $0) == nil })
        else {
            focusFirstError()
            return
        }

        let file = attachmentData.map {
            MultipartFilePart(
                data: $0,
                name: "attachment",
                filename: attachmentName ?? "attachment.jpg",
                mimeType: "image/jpeg"
            )
        }

        Task {
            let success = await viewModel.createRequest(
                startDate: Self.apiDate.string(from: startDate),
                endDate: Self.apiDate.string(from: endDate),
                leaveTypeId: type.id,
                substituteId: substitute.id,
                reason: reason,
                attachment: file
            )
            if success {
                showSuccess = true
            } else {
                showToast(viewModel.errorMessage ?? L10n.LeaveRequest.submitFailedFallback)
            }
        }
    }
}
