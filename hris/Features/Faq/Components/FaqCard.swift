import SwiftUI

struct FaqCard: View {
    @Environment(FaqViewModel.self) private var viewModel

    let item: FaqItem

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
            if isExpanded {
                answerSection
            }
        }
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppColors.border, lineWidth: 1)
        )
    }

    private var headerRow: some View {
        Button(action: toggle) {
            HStack(spacing: 12) {
                questionIcon
                Text(item.question ?? "-")
                    .appFont(15, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.down")
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(isExpanded ? AppColors.primary : AppColors.grey)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }

    private var questionIcon: some View {
        Image(systemName: "questionmark.circle")
            .appFont(20)
            .foregroundStyle(AppColors.primaryText)
            .padding(8)
            .background(AppColors.primary.opacity(0.1), in: Circle())
    }

    private var answerSection: some View {
        Group {
            if viewModel.isDetailLoading(item.id ?? 0) {
                ProgressView()
                    .controlSize(.small)
                    .tint(AppColors.primaryText)
                    .padding(.vertical, 8)
            } else {
                Text(item.answer ?? "-")
                    .appFont(14)
                    .foregroundStyle(AppColors.textBody)
                    .lineSpacing(4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
    }

    private var cardBackground: some View {
        AppColors.surface
    }

    private func toggle() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isExpanded.toggle()
        }
        guard isExpanded, item.answer == nil, let id = item.id else { return }
        Task { await viewModel.fetchFaqDetail(id) }
    }
}
