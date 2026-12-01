import SwiftUI

struct FaqScreen: View {
    @Environment(FaqViewModel.self) private var viewModel

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
            .navigationTitle(L10n.Account.faq)
            .navigationBarTitleDisplayMode(.inline)
            .plainBackButton()
            .task {
                await viewModel.fetchFaqs()
            }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            loadingState
        } else if let message = viewModel.errorMessage {
            errorState(message)
        } else if filteredFaqs.isEmpty {
            emptyState
        } else {
            faqList
        }
    }

    private var loadingState: some View {
        ProgressView()
            .controlSize(.large)
            .tint(AppColors.primaryText)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.circle")
                .appFont(64)
                .foregroundStyle(AppColors.grey.opacity(0.3))
            Text(message)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
            Button {
                Task { await viewModel.fetchFaqs(force: true) }
            } label: {
                Text(L10n.Common.retry)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.pressable)
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .appFont(64)
                .foregroundStyle(AppColors.grey.opacity(0.3))
            Text(L10n.Faq.emptyState)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var faqList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredFaqs) { item in
                    FaqCard(item: item)
                }
            }
            .padding(16)
        }
        .refreshable {
            await viewModel.fetchFaqs(force: true)
        }
    }

    private var filteredFaqs: [FaqItem] {
        viewModel.faqs
    }
}
