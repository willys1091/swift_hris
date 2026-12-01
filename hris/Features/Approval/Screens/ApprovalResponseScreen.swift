import SwiftUI

struct ApprovalResponseScreen: View {
    let actId: Int
    let modul: String
    let actionType: String
    let title: String?
    let requester: String?
    var onSuccess: ((String) -> Void)? = nil

    @Environment(ApprovalViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @State private var note = ""
    @State private var errorText = ""
    @State private var showError = false
    @FocusState private var noteFocused: Bool

    private var themeColor: Color {
        actionType == "Approve" ? Color(hex: 0x36B37E) : AppColors.red
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                headerCard
                CustomLabel(label: L10n.Approval.addNoteLabel)
                    .padding(.top, 24)
                noteField
                    .padding(.top, 8)
                CustomButton(
                    label: actionType == "Approve"
                        ? L10n.Approval.confirmApprove
                        : L10n.Approval.confirmReject,
                    action: { Task { await submit() } },
                    isLoading: viewModel.isLoading,
                    color: themeColor
                )
                .padding(.top, 30)
                cancelButton
                    .padding(.top, 10)
            }
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Approval.responseTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .customSnackbar(message: errorText, type: .error, isPresented: $showError)
    }

    private var headerCard: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(themeColor.opacity(0.1))
                    .frame(width: 80, height: 80)
                Image(systemName: actionType == "Approve" ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .appFont(50)
                    .foregroundStyle(themeColor)
            }
            Text(L10n.Approval.actionRequestTitle(L10n.Approval.actionLabel(actionType)))
                .appFont(22, weight: .bold)
                .foregroundStyle(themeColor)
                .padding(.top, 16)
            Text(title ?? L10n.Approval.noTitle)
                .appFont(16, weight: .semibold)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
            Text(L10n.Approval.byRequester(requester ?? L10n.Approval.unknown))
                .appFont(13)
                .foregroundStyle(AppColors.textBody)
                .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .hrisCard(cornerRadius: 20)
    }

    private var noteField: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $note)
                .focused($noteFocused)
                .appFont(14)
                .foregroundStyle(AppColors.textTitle)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(height: 120)
                .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
                .disabled(viewModel.isLoading)
            if note.isEmpty {
                Text(L10n.Approval.reasonPlaceholder)
                    .appFont(14)
                    .foregroundStyle(AppColors.grey)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 16)
                    .allowsHitTesting(false)
            }
        }
    }

    private var cancelButton: some View {
        Button {
            dismiss()
        } label: {
            Text(L10n.Common.cancel)
                .appFont(14, weight: .medium)
                .foregroundStyle(AppColors.grey)
        }
        .buttonStyle(.pressable)
        .disabled(viewModel.isLoading)
        .frame(maxWidth: .infinity)
    }

    private func submit() async {
        noteFocused = false
        let notes = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if actionType == "Reject" && notes.isEmpty {
            Haptics.warning()
            errorText = L10n.Approval.rejectionReasonRequired
            showError = true
            return
        }

        let success = await viewModel.executeAction(modul: modul, actId: actId, remarks: notes)
        if success {
            Haptics.success()
            dismiss()
            onSuccess?(
                actionType == "Approve"
                    ? L10n.Approval.approveSuccessMessage
                    : L10n.Approval.rejectSuccessMessage
            )
        } else if let message = viewModel.errorMessage {
            Haptics.error()
            errorText = message
            showError = true
        }
    }
}
