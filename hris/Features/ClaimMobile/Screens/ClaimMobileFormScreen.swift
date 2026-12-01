import SwiftUI
import UIKit
import UniformTypeIdentifiers
import PhotosUI

struct ClaimMobileFormScreen: View {
    private static var displayDate: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "dd MMM yyyy"
        return formatter
    }

    private static let apiDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    @Environment(ClaimMobileViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @State private var phone = ""
    @State private var amount = ""
    @State private var remarks = ""
    @State private var purchaseDate: Foundation.Date?
    @State private var selectedMonth: Int? = Calendar.current.component(.month, from: Foundation.Date())
    @State private var selectedYear: Int? = Calendar.current.component(.year, from: Foundation.Date())
    @State private var attachmentData: Foundation.Data?
    @State private var attachmentName: String?
    @State private var attachmentMimeType: String?
    @State private var showDateSheet = false
    @State private var showPeriodSheet = false
    @State private var showSourceDialog = false
    @State private var pendingAttachmentSource: AttachmentSource?
    @State private var showCameraPicker = false
    @State private var showPhotosPicker = false
    @State private var photosItem: PhotosPickerItem?
    @State private var showDocumentImporter = false
    @State private var showSuccess = false
    @State private var snackbarMessage = ""
    @State private var showSnackbar = false
    @State private var showErrors = false
    @State private var scrollTarget: Field?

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
        .navigationTitle(L10n.ClaimMobile.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .safeAreaInset(edge: .bottom) {
            FormSubmitBar(label: L10n.ClaimMobile.submitClaim, isLoading: viewModel.isLoading) {
                submit()
            }
        }
        .sheet(isPresented: $showDateSheet) {
            ClaimDateWheelSheet(initialDate: purchaseDate) { picked in
                purchaseDate = picked
            }
            .presentationDetents([.height(300)])
        }
        .sheet(isPresented: $showPeriodSheet) {
            ClaimPeriodWheelSheet(
                initialMonth: selectedMonth ?? Calendar.current.component(.month, from: Foundation.Date()),
                initialYear: selectedYear ?? Calendar.current.component(.year, from: Foundation.Date())
            ) { month, year in
                selectedMonth = month
                selectedYear = year
            }
            .presentationDetents([.height(300)])
        }
        .sheet(isPresented: $showSourceDialog, onDismiss: {
            // Dijalankan setelah sheet tertutup agar tidak bentrok dengan modal berikutnya.
            defer { pendingAttachmentSource = nil }
            switch pendingAttachmentSource {
            case .camera: showCameraPicker = true
            case .gallery: showPhotosPicker = true
            case .document: showDocumentImporter = true
            case nil: break
            }
        }) {
            AttachmentSourceSheet(
                title: L10n.ClaimMobile.selectSource,
                options: [
                    (source: .camera, icon: "camera.fill", label: L10n.ClaimMobile.sourceCamera),
                    (source: .gallery, icon: "photo.on.rectangle", label: L10n.ClaimMobile.sourceGallery),
                    (source: .document, icon: "doc.fill", label: L10n.ClaimMobile.sourceDocument),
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
        .fileImporter(
            isPresented: $showDocumentImporter,
            allowedContentTypes: [.pdf, .jpeg, .png],
            allowsMultipleSelection: false,
            onCompletion: handleDocument
        )
        .successDialog(
            isPresented: $showSuccess,
            title: L10n.ClaimMobile.successTitle,
            message: L10n.ClaimMobile.submitSuccessMessage,
            onPressed: { dismiss() }
        )
        .customSnackbar(message: snackbarMessage, type: .error, isPresented: $showSnackbar)
    }

    private var formContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            CustomLabel(label: L10n.ClaimMobile.labelPhone)
                .id(Field.phone)
            phoneField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .phone))
            CustomLabel(label: L10n.ClaimMobile.labelPurchaseDate)
                .id(Field.purchaseDate)
                .padding(.top, 16)
            dateField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .purchaseDate))
            CustomLabel(label: L10n.ClaimMobile.labelPeriod)
                .id(Field.period)
                .padding(.top, 16)
            periodField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .period))
            CustomLabel(label: L10n.ClaimMobile.labelAmount)
                .id(Field.amount)
                .padding(.top, 16)
            amountField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .amount))
            CustomLabel(label: L10n.ClaimMobile.labelRemarks)
                .padding(.top, 16)
            remarksField
                .padding(.top, 8)
            CustomLabel(label: L10n.ClaimMobile.labelAttachment)
                .id(Field.attachment)
                .padding(.top, 16)
            attachmentField
                .padding(.top, 8)
            FieldErrorText(message: error(for: .attachment))
        }
        .padding(.bottom, 8)
    }

    private enum Field: CaseIterable {
        case phone, purchaseDate, period, amount, attachment
    }

    private func focusFirstError() {
        scrollTarget = Field.allCases.first { error(for: $0) != nil }
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        AccessibilityNotification.Announcement(L10n.Common.fixHighlightedFields).post()
    }

    private func error(for field: Field) -> String? {
        guard showErrors else { return nil }
        switch field {
        case .phone: return phone.isEmpty ? L10n.ClaimMobile.validationPhone : nil
        case .purchaseDate: return purchaseDate == nil ? L10n.ClaimMobile.validationPurchaseDate : nil
        case .period: return selectedMonth == nil || selectedYear == nil ? L10n.ClaimMobile.validationPeriod : nil
        case .amount: return amount.isEmpty ? L10n.ClaimMobile.validationAmount : nil
        case .attachment: return attachmentData == nil ? L10n.ClaimMobile.validationAttachment : nil
        }
    }

    private var phoneField: some View {
        inputRow(icon: "iphone", error: error(for: .phone) != nil) {
            TextField(L10n.ClaimMobile.phonePlaceholder, text: $phone)
                .appFont(14)
                .keyboardType(.phonePad)
                .onChange(of: phone) { _, newValue in
                    let digits = String(newValue.filter(\.isNumber).prefix(13))
                    if digits != newValue { phone = digits }
                }
        }
    }

    private var amountField: some View {
        inputRow(icon: "banknote", error: error(for: .amount) != nil) {
            TextField(L10n.ClaimMobile.amountPlaceholder, text: $amount)
                .appFont(14)
                .keyboardType(.numberPad)
                .onChange(of: amount) { _, newValue in
                    let digits = newValue.filter(\.isNumber)
                    if digits != newValue { amount = digits }
                }
        }
    }

    private var remarksField: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "bubble.left")
                .appFont(20)
                .foregroundStyle(AppColors.primaryText)
            TextField(L10n.ClaimMobile.remarksPlaceholder, text: $remarks, axis: .vertical)
                .appFont(14)
                .lineLimit(3, reservesSpace: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
        .fieldOutline(error: false)
    }

    private var dateField: some View {
        Button {
            showDateSheet = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .appFont(20)
                    .foregroundStyle(AppColors.primaryText)
                Text(purchaseDate.map { Self.displayDate.string(from: $0) } ?? L10n.ClaimMobile.selectPurchaseDate)
                    .appFont(14)
                    .foregroundStyle(purchaseDate == nil ? AppColors.grey : AppColors.textTitle)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: error(for: .purchaseDate) != nil)
        }
        .buttonStyle(.pressable)
    }

    private var periodDisplay: String {
        guard let selectedMonth, let selectedYear else { return L10n.ClaimMobile.selectPeriod }
        return "\(L10n.ClaimMobile.monthNames[selectedMonth - 1]) \(selectedYear)"
    }

    private var periodField: some View {
        Button {
            showPeriodSheet = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "calendar.badge.clock")
                    .appFont(20)
                    .foregroundStyle(AppColors.primaryText)
                Text(periodDisplay)
                    .appFont(14)
                    .foregroundStyle(selectedMonth == nil ? AppColors.grey : AppColors.textTitle)
                Spacer()
                Image(systemName: "chevron.down")
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.primaryText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            .fieldOutline(error: error(for: .period) != nil)
        }
        .buttonStyle(.pressable)
    }

    private var attachmentField: some View {
        Button {
            showSourceDialog = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "paperclip")
                    .appFont(20)
                    .foregroundStyle(AppColors.primaryText)
                VStack(alignment: .leading, spacing: 2) {
                    Text(attachmentName ?? L10n.ClaimMobile.noFileChosen)
                        .appFont(12, weight: .semibold)
                        .foregroundStyle(attachmentName != nil ? AppColors.primary : AppColors.grey)
                        .lineLimit(1)
                    Text(L10n.ClaimMobile.attachmentHint)
                        .appFont(10)
                        .foregroundStyle(AppColors.grey)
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

    private func inputRow(icon: String, error: Bool, @ViewBuilder field: () -> some View) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .appFont(20)
                .foregroundStyle(AppColors.primaryText)
            field()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
        .fieldOutline(error: error)
    }

    private func handleImage(_ image: UIImage) {
        guard let data = image.uploadData() else { return }
        attachmentData = data
        attachmentName = "attachment_\(Int(Foundation.Date().timeIntervalSince1970)).jpg"
        attachmentMimeType = "image/jpeg"
    }

    private func handleDocument(_ result: Result<[URL], any Swift.Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing { url.stopAccessingSecurityScopedResource() }
        }
        guard let data = try? Foundation.Data(contentsOf: url) else { return }

        // Pemilih dokumen ikut menerima JPEG/PNG, dan gambar dari situ harus
        // lewat kompresi yang sama seperti dari kamera/galeri — kalau tidak,
        // satu-satunya jalur yang mengirim foto mentah tinggal di sini.
        if let image = UIImage(data: data) {
            handleImage(image)
            return
        }

        // PDF tidak bisa diperkecil di sini, jadi yang dicek batas servernya —
        // kalau tidak, pengguna baru tahu setelah form terisi penuh dan
        // submit-nya ditolak 422.
        if data.count > ImageUpload.maxBytes {
            showToast(L10n.Core.fileTooLarge)
            return
        }

        attachmentData = data
        attachmentName = url.lastPathComponent
        attachmentMimeType = UTType(filenameExtension: url.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
    }

    private func showToast(_ message: String) {
        snackbarMessage = message
        showSnackbar = true
    }

    private func submit() {
        showErrors = true
        guard Field.allCases.allSatisfy({ error(for: $0) == nil }),
              let purchaseDate,
              let selectedMonth,
              let selectedYear,
              let attachmentData
        else {
            focusFirstError()
            return
        }

        let file = MultipartFilePart(
            data: attachmentData,
            name: "attachment",
            filename: attachmentName ?? "attachment.jpg",
            mimeType: attachmentMimeType ?? "image/jpeg"
        )

        Task {
            let success = await viewModel.createMobile(
                purchaseDate: Self.apiDate.string(from: purchaseDate),
                phone: phone,
                amount: amount,
                remarks: remarks,
                attachment: file,
                periodMonth: selectedMonth,
                periodYear: selectedYear
            )
            if success {
                showSuccess = true
            } else {
                showToast(viewModel.errorMessage ?? L10n.ClaimMobile.submitFailedFallback)
            }
        }
    }
}

private struct ClaimDateWheelSheet: View {
    let initialDate: Foundation.Date?
    let onDone: (Foundation.Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var tempDate = Foundation.Date()

    private var minDate: Foundation.Date {
        let year = Calendar.current.component(.year, from: Foundation.Date())
        return Calendar.current.date(from: DateComponents(year: year - 1, month: 1, day: 1)) ?? Foundation.Date()
    }

    private var maxDate: Foundation.Date {
        let year = Calendar.current.component(.year, from: Foundation.Date())
        return Calendar.current.date(from: DateComponents(year: year + 1, month: 12, day: 31)) ?? Foundation.Date()
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            DatePicker(
                "",
                selection: $tempDate,
                in: minDate...maxDate,
                displayedComponents: .date
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(AppColors.surface)
        .onAppear {
            var start = initialDate ?? Foundation.Date()
            if start < minDate { start = minDate }
            tempDate = start
        }
    }

    private var header: some View {
        HStack {
            Button(L10n.Common.cancel) { dismiss() }
                .appFont(16)
                .foregroundStyle(AppColors.grey)
            Spacer()
            Button(L10n.Common.done) {
                dismiss()
                onDone(tempDate)
            }
            .appFont(16, weight: .bold)
            .foregroundStyle(AppColors.primaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private struct ClaimPeriodWheelSheet: View {
    let onDone: (Int, Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var tempMonth: Int
    @State private var tempYear: Int

    init(initialMonth: Int, initialYear: Int, onDone: @escaping (Int, Int) -> Void) {
        self.onDone = onDone
        _tempMonth = State(initialValue: initialMonth)
        _tempYear = State(initialValue: initialYear)
    }

    private var currentYear: Int {
        Calendar.current.component(.year, from: Foundation.Date())
    }

    private var years: [Int] {
        tempMonth == 12 ? [currentYear, currentYear + 1] : [currentYear]
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            wheels
        }
        .background(AppColors.surface)
        .onChange(of: tempMonth) {
            if !years.contains(tempYear) {
                tempYear = currentYear
            }
        }
    }

    private var header: some View {
        HStack {
            Button(L10n.Common.cancel) { dismiss() }
                .appFont(16)
                .foregroundStyle(AppColors.grey)
            Spacer()
            Button(L10n.Common.done) {
                dismiss()
                onDone(tempMonth, tempYear)
            }
            .appFont(16, weight: .bold)
            .foregroundStyle(AppColors.primaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var wheels: some View {
        HStack(spacing: 0) {
            Picker("", selection: $tempMonth) {
                ForEach(1...12, id: \.self) { month in
                    Text(L10n.ClaimMobile.monthNames[month - 1]).tag(month)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .clipped()
            Picker("", selection: $tempYear) {
                ForEach(years, id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .clipped()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
