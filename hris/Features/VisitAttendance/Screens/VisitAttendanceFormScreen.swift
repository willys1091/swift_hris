import SwiftUI
import UIKit
import PhotosUI

struct VisitAttendanceFormScreen: View {
    private enum FieldTarget: String, Identifiable {
        case checkIn
        case checkOut

        var id: String { rawValue }
    }

    @Environment(VisitAttendanceViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSite: VisitSite?
    @State private var requestDate: Foundation.Date?
    @State private var checkInTime: Foundation.Date?
    @State private var checkOutTime: Foundation.Date?
    @State private var reason = ""
    @State private var includeCheckIn = false
    @State private var includeCheckOut = false
    @State private var checkInImageData: Foundation.Data?
    @State private var checkInFileName: String?
    @State private var checkOutImageData: Foundation.Data?
    @State private var checkOutFileName: String?
    @State private var showDatePicker = false
    @State private var showSitePicker = false
    @State private var activeTimeTarget: FieldTarget?
    @State private var activeAttachmentTarget: FieldTarget?
    @State private var showSourcePicker = false
    @State private var pendingAttachmentSource: AttachmentSource?
    @State private var cameraTarget: FieldTarget?
    @State private var showPhotosPicker = false
    @State private var photosItem: PhotosPickerItem?
    @State private var showSuccessDialog = false
    @State private var showErrorSnackbar = false
    @State private var showErrors = false
    @State private var scrollTarget: Field?
    @State private var snackbarMessage = ""

    private static var displayDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "EEEE, dd MMM yyyy"
        return formatter
    }

    private static let apiDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            ScrollViewReader { proxy in
                formContent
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
        .navigationTitle(L10n.VisitAttendance.formTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .safeAreaInset(edge: .bottom) {
            FormSubmitBar(label: L10n.VisitAttendance.sendRequest, isLoading: viewModel.isLoading) {
                validateAndSubmit()
            }
        }
        .sheet(isPresented: $showDatePicker) { datePickerSheet }
        .sheet(isPresented: $showSitePicker) {
            VisitSitePickerSheet(selected: $selectedSite)
        }
        .sheet(item: $activeTimeTarget) { target in timePickerSheet(target) }
        .sheet(isPresented: $showSourcePicker, onDismiss: {
            defer { pendingAttachmentSource = nil }
            guard let target = activeAttachmentTarget else { return }
            switch pendingAttachmentSource {
            case .camera: cameraTarget = target
            case .gallery: showPhotosPicker = true
            default: break
            }
        }) {
            AttachmentSourceSheet(
                title: L10n.VisitAttendance.selectSource,
                options: [
                    (source: .camera, icon: "camera.fill", label: L10n.VisitAttendance.sourceCamera),
                    (source: .gallery, icon: "photo.on.rectangle", label: L10n.VisitAttendance.sourceGallery),
                ],
                selection: $pendingAttachmentSource
            )
        }
        .fullScreenCover(item: $cameraTarget) { target in
            ImagePickerView { image in
                handlePickedImage(image, target: target)
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showPhotosPicker, selection: $photosItem, matching: .images)
        .onChange(of: photosItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Foundation.Data.self),
                   let image = UIImage(data: data),
                   let target = activeAttachmentTarget {
                    handlePickedImage(image, target: target)
                }
                photosItem = nil
            }
        }
        .successDialog(
            isPresented: $showSuccessDialog,
            message: L10n.VisitAttendance.submitSuccessMessage,
            onPressed: { dismiss() }
        )
        .customSnackbar(message: snackbarMessage, type: .error, isPresented: $showErrorSnackbar)
    }

    private var formContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                CustomLabel(label: L10n.VisitAttendance.labelRequestDate)
                .id(Field.date)
                dateField
                    .padding(.top, 8)
                FieldErrorText(message: error(for: .date))
                CustomLabel(label: L10n.VisitAttendance.labelSite)
                    .id(Field.site)
                    .padding(.top, 24)
                siteField
                    .padding(.top, 8)
                FieldErrorText(message: error(for: .site))
                switchRow(L10n.VisitAttendance.includeCheckIn, isOn: $includeCheckIn)
                    .id(Field.checkInTime)
                    .padding(.top, 24)
                if includeCheckIn {
                    timeBlock(
                        title: L10n.VisitAttendance.checkInTime,
                        time: checkInTime,
                        fileName: checkInFileName,
                        target: .checkIn
                    )
                    .padding(.top, 8)
                }
                switchRow(L10n.VisitAttendance.includeCheckOut, isOn: $includeCheckOut)
                    .id(Field.checkOutTime)
                    .padding(.top, 16)
                if includeCheckOut {
                    timeBlock(
                        title: L10n.VisitAttendance.checkOutTime,
                        time: checkOutTime,
                        fileName: checkOutFileName,
                        target: .checkOut
                    )
                    .padding(.top, 8)
                }
                FieldErrorText(message: error(for: .include))
                    .id(Field.include)
                CustomLabel(label: L10n.VisitAttendance.labelReason)
                    .id(Field.reason)
                    .padding(.top, 24)
                reasonField
                    .padding(.top, 8)
                FieldErrorText(message: error(for: .reason))
            }
            .padding(16)
            .animation(.easeInOut(duration: 0.3), value: includeCheckIn)
            .animation(.easeInOut(duration: 0.3), value: includeCheckOut)
        }
        .onChange(of: includeCheckIn) { _, newValue in
            if !newValue {
                checkInTime = nil
                checkInImageData = nil
                checkInFileName = nil
            }
        }
        .onChange(of: includeCheckOut) { _, newValue in
            if !newValue {
                checkOutTime = nil
                checkOutImageData = nil
                checkOutFileName = nil
            }
        }
    }

    private enum Field: CaseIterable {
        case site, date, include, checkInTime, checkOutTime, reason
    }

    private func focusFirstError() {
        scrollTarget = Field.allCases.first { error(for: $0) != nil }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        AccessibilityNotification.Announcement(L10n.Common.fixHighlightedFields).post()
    }

    private func error(for field: Field) -> String? {
        guard showErrors else { return nil }
        switch field {
        case .site: return selectedSite == nil ? L10n.VisitAttendance.validationSite : nil
        case .date: return requestDate == nil ? L10n.VisitAttendance.validationRequestDate : nil
        case .include: return !includeCheckIn && !includeCheckOut ? L10n.VisitAttendance.validationIncludeOne : nil
        case .checkInTime: return includeCheckIn && checkInTime == nil ? L10n.VisitAttendance.validationCheckInTime : nil
        case .checkOutTime: return includeCheckOut && checkOutTime == nil ? L10n.VisitAttendance.validationCheckOutTime : nil
        case .reason:
            return reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? L10n.VisitAttendance.validationReason : nil
        }
    }

    private func switchRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .appFont(14, weight: .semibold)
                .foregroundStyle(AppColors.textTitle)
        }
        .tint(AppColors.primaryText)
    }

    private var dateField: some View {
        Button {
            showDatePicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .appFont(18)
                    .foregroundStyle(AppColors.primaryText)
                Text(requestDate.map { Self.displayDateFormatter.string(from: $0) } ?? L10n.VisitAttendance.selectDate)
                    .appFont(14)
                    .foregroundStyle(requestDate == nil ? AppColors.grey : AppColors.textTitle)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 16)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .errorOutline(error(for: .date) != nil)
        }
        .buttonStyle(.pressable)
    }

    private var siteField: some View {
        Button {
            showSitePicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "mappin.and.ellipse")
                    .appFont(18)
                    .foregroundStyle(AppColors.primaryText)
                if let selectedSite {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedSite.name)
                            .appFont(14, weight: .semibold)
                            .foregroundStyle(AppColors.textTitle)
                        if !selectedSite.address.isEmpty {
                            Text(selectedSite.address)
                                .appFont(11)
                                .foregroundStyle(AppColors.textBody)
                                .lineLimit(1)
                        }
                    }
                } else {
                    Text(viewModel.isLoadingSite ? L10n.VisitAttendance.loadingSites : L10n.VisitAttendance.selectSite)
                        .appFont(14)
                        .foregroundStyle(AppColors.grey)
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .appFont(14)
                    .foregroundStyle(AppColors.primaryText)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 16)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .errorOutline(error(for: .site) != nil)
        }
        .buttonStyle(.pressable)
    }

    private func timeBlock(title: String, time: Foundation.Date?, fileName: String?, target: FieldTarget) -> some View {
        VStack(spacing: 12) {
            Button {
                activeTimeTarget = target
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "clock")
                        .appFont(18)
                        .foregroundStyle(AppColors.primaryText)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .appFont(10)
                            .foregroundStyle(AppColors.grey)
                        Text(time.map { Self.timeFormatter.string(from: $0) } ?? L10n.VisitAttendance.selectTime)
                            .appFont(14, weight: .semibold)
                            .foregroundStyle(time == nil ? AppColors.grey : AppColors.textTitle)
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
                .errorOutline(error(for: target == .checkIn ? .checkInTime : .checkOutTime) != nil)
            }
            .buttonStyle(.pressable)
            if let message = error(for: target == .checkIn ? .checkInTime : .checkOutTime) {
                FieldErrorText(message: message)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, -12)
            }
            Button {
                activeAttachmentTarget = target
                showSourcePicker = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "paperclip")
                        .appFont(18)
                        .foregroundStyle(AppColors.primaryText)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.VisitAttendance.attachProof)
                            .appFont(12, weight: .semibold)
                            .foregroundStyle(AppColors.textTitle)
                        Text(fileName ?? L10n.VisitAttendance.noFileChosen)
                            .appFont(11)
                            .foregroundStyle(fileName == nil ? AppColors.grey : AppColors.primary)
                            .lineLimit(1)
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(AppColors.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppColors.grey.opacity(0.15))
                )
            }
            .buttonStyle(.pressable)
        }
        .padding(.top, 8)
    }

    private var reasonField: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $reason)
                .appFont(14)
                .foregroundStyle(AppColors.textTitle)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(height: 110)
                .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
                .errorOutline(error(for: .reason) != nil)
            if reason.isEmpty {
                Text(L10n.VisitAttendance.reasonPlaceholder)
                    .appFont(14)
                    .foregroundStyle(AppColors.grey)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 16)
                    .allowsHitTesting(false)
            }
        }
    }

    private var datePickerSheet: some View {
        DatePicker(
            L10n.VisitAttendance.requestDate,
            selection: Binding(
                get: { requestDate ?? Foundation.Date() },
                set: { newValue in
                    requestDate = newValue
                    showDatePicker = false
                }
            ),
            in: datePickerRange,
            displayedComponents: .date
        )
        .datePickerStyle(.graphical)
        .tint(AppColors.primaryText)
        .padding()
        .presentationDetents([.height(480), .large])
    }

    private var datePickerRange: ClosedRange<Foundation.Date> {
        let calendar = Calendar.current
        let start = calendar.date(from: DateComponents(year: 2020, month: 1, day: 1)) ?? .distantPast
        let end = calendar.date(byAdding: .year, value: 1, to: Foundation.Date()) ?? .distantFuture
        return start...end
    }

    private func timePickerSheet(_ target: FieldTarget) -> some View {
        VStack(spacing: 16) {
            Text(target == .checkIn ? L10n.VisitAttendance.checkInTime : L10n.VisitAttendance.checkOutTime)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
            DatePicker(
                "",
                selection: Binding(
                    get: { (target == .checkIn ? checkInTime : checkOutTime) ?? Foundation.Date() },
                    set: { newValue in
                        if target == .checkIn {
                            checkInTime = newValue
                        } else {
                            checkOutTime = newValue
                        }
                    }
                ),
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            CustomButton(
                label: L10n.Common.done,
                action: {
                    if target == .checkIn {
                        checkInTime = checkInTime ?? Foundation.Date()
                    } else {
                        checkOutTime = checkOutTime ?? Foundation.Date()
                    }
                    activeTimeTarget = nil
                }
            )
        }
        .padding(24)
        .presentationDetents([.height(360)])
    }

    private func handlePickedImage(_ image: UIImage, target: FieldTarget) {
        guard let data = image.uploadData() else { return }
        let timestamp = Int(Foundation.Date().timeIntervalSince1970)
        if target == .checkIn {
            checkInImageData = data
            checkInFileName = "checkin_\(timestamp).jpg"
        } else {
            checkOutImageData = data
            checkOutFileName = "checkout_\(timestamp).jpg"
        }
    }

    private func validateAndSubmit() {
        showErrors = true
        guard Field.allCases.allSatisfy({ error(for: $0) == nil }), let selectedSite, let requestDate else {
            focusFirstError()
            return
        }

        let formattedDate = Self.apiDateFormatter.string(from: requestDate)
        let checkInStr = includeCheckIn ? checkInTime.map { Self.timeFormatter.string(from: $0) } : nil
        let checkOutStr = includeCheckOut ? checkOutTime.map { Self.timeFormatter.string(from: $0) } : nil

        Task {
            let success = await viewModel.createVisit(
                siteId: selectedSite.id,
                date: formattedDate,
                checkIn: checkInStr,
                checkOut: checkOutStr,
                reason: reason,
                attachmentInData: checkInImageData,
                attachmentOutData: checkOutImageData
            )
            if success {
                showSuccessDialog = true
            } else {
                showError(viewModel.errorMessage ?? L10n.VisitAttendance.submitFailedFallback)
            }
        }
    }

    private func showError(_ message: String) {
        snackbarMessage = message
        showErrorSnackbar = true
    }
}
