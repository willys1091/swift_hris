import SwiftUI

struct LeaveTypePickerSheet: View {
    @Environment(LeaveTypeViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @Binding var selected: LeaveType?
    let onSelect: (LeaveType) -> Void

    var body: some View {
        NavigationStack {
            List(viewModel.leaveTypes) { type in
                row(type)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 2, trailing: 16))
            }
            .listStyle(.plain)
            .navigationTitle(L10n.LeaveRequest.selectLeaveTypeTitle)
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if viewModel.isLoading && viewModel.leaveTypes.isEmpty {
                    ProgressView()
                        .tint(AppColors.primaryText)
                } else if viewModel.leaveTypes.isEmpty {
                    Text(L10n.LeaveRequest.noLeaveTypeFound)
                        .appFont(14)
                        .foregroundStyle(AppColors.grey)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func row(_ type: LeaveType) -> some View {
        let isSelected = selected?.id == type.id
        return Button {
            selected = type
            onSelect(type)
            dismiss()
        } label: {
            HStack(spacing: 12) {
                icon(type)
                VStack(alignment: .leading, spacing: 2) {
                    Text(type.name)
                        .appFont(14, weight: .semibold)
                        .foregroundStyle(AppColors.textTitle)
                    if let subtitle = subtitle(type) {
                        Text(subtitle)
                            .appFont(12)
                            .foregroundStyle(AppColors.textBody)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .appFont(22)
                        .foregroundStyle(AppColors.primaryText)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                isSelected ? AppColors.primary.opacity(0.08) : Color.clear,
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
        .buttonStyle(.pressable)
    }

    private func icon(_ type: LeaveType) -> some View {
        Image(systemName: "calendar.badge.checkmark")
            .appFont(17, weight: .medium)
            .foregroundStyle(AppColors.primaryText)
            .frame(width: 40, height: 40)
            .background(AppColors.primary.opacity(0.1), in: Circle())
    }

    private func subtitle(_ type: LeaveType) -> String? {
        var parts: [String] = []
        if let quota = type.quotaDays, quota > 0 {
            parts.append(L10n.LeaveRequest.quotaDays(quota))
        }
        if type.hasMaxDays {
            parts.append(L10n.LeaveRequest.maxDaysShort(type.maxRequestDays, type.isWorkingMaxDays))
        }
        if type.requireAttachment {
            parts.append(L10n.LeaveRequest.attachmentRequiredInfo)
        }
        return parts.isEmpty ? nil : parts.prefix(2).joined(separator: " • ")
    }
}
