import SwiftUI

struct NewsListScreen: View {
    @Environment(NewsViewModel.self) private var viewModel

    @State private var selectedType: NewsType?
    @State private var isFetchingMore = false
    @State private var showScrollToTop = false
    @State private var scrollPosition = ScrollPosition()
    @State private var detailItem: NewsPayload?

    private static let filters: [NewsType?] = [nil] + NewsType.allCases.map { $0 }

    var body: some View {
        VStack(spacing: 0) {
            categoryChips
                .padding(EdgeInsets(top: 16, leading: 16, bottom: 8, trailing: 16))
            content
        }
        .background(AppColors.background)
        .overlay(alignment: .bottomTrailing) { scrollToTopButton }
        .navigationTitle(L10n.News.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .navigationDestination(item: $detailItem) { item in
            NewsDetailScreen(news: item)
        }
        .task {
            isFetchingMore = false
            await viewModel.fetchNews(type: selectedType)
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Self.filters, id: \.self) { type in
                    categoryChip(type)
                }
            }
        }
        .frame(height: 38)
    }

    private func categoryChip(_ type: NewsType?) -> some View {
        FilterChip(title: type?.label ?? L10n.News.filterAll, isSelected: selectedType == type) {
            guard selectedType != type else { return }
            selectedType = type
            isFetchingMore = false
            Task { await viewModel.fetchNews(type: type) }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let message = viewModel.errorMessage, viewModel.allNews.isEmpty {
            errorState(message)
        } else if !showSkeleton && filteredNews.isEmpty {
            emptyState
        } else {
            newsList
        }
    }

    private var newsList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(displayItems) { item in
                    NewsCard(item: item) {
                        detailItem = item
                    }
                    .padding(.bottom, 16)
                    .onAppear {
                        if item.id == filteredNews.last?.id {
                            loadMore()
                        }
                    }
                }
                if !showSkeleton {
                    listFooter
                }
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16))
            .redacted(reason: showSkeleton ? .placeholder : [])
            .allowsHitTesting(!showSkeleton)
        }
        .scrollPosition($scrollPosition)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y > 300
        } action: { _, show in
            withAnimation(.easeInOut(duration: 0.2)) {
                showScrollToTop = show
            }
        }
        .refreshable {
            isFetchingMore = false
            await viewModel.fetchNews(isRefresh: true)
        }
    }

    private var listFooter: some View {
        Group {
            if !viewModel.hasMore {
                Text(L10n.News.noMoreNews)
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
                    .padding(.vertical, 20)
            } else {
                ProgressView()
                    .tint(AppColors.primaryText)
                    .padding(20)
                    .onAppear { loadMore() }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 0) {
            Image(systemName: "exclamationmark.circle")
                .appFont(48)
                .foregroundStyle(AppColors.red)
            Text(message)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
            retryButton
                .padding(.top, 16)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var retryButton: some View {
        Button {
            isFetchingMore = false
            Task { await viewModel.fetchNews(isRefresh: true) }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "arrow.clockwise")
                    .appFont(18)
                Text(L10n.Common.retry)
                    .appFont(14, weight: .semibold)
            }
            .foregroundStyle(AppColors.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.pressable)
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "newspaper",
            color: AppColors.categoryPolicy,
            title: L10n.Dashboard.noNewsTitle,
            message: L10n.Dashboard.noNewsHint
        )
    }

    @ViewBuilder
    private var scrollToTopButton: some View {
        if showScrollToTop {
            Button {
                withAnimation(.easeInOut(duration: 0.5)) {
                    scrollPosition.scrollTo(edge: .top)
                }
            } label: {
                Image(systemName: "arrow.up")
                    .appFont(16, weight: .semibold)
                    .foregroundStyle(AppColors.white)
                    .frame(width: 40, height: 40)
                    .background(AppColors.primary, in: Circle())
                    .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
            }
            .buttonStyle(.pressable)
            .padding(16)
            .transition(.scale.combined(with: .opacity))
        }
    }

    private var showSkeleton: Bool {
        viewModel.isLoading && viewModel.allNews.isEmpty
    }

    private var displayItems: [NewsPayload] {
        showSkeleton ? skeletonItems : filteredNews
    }

    private var skeletonItems: [NewsPayload] {
        (0..<5).map { index in
            NewsPayload(
                id: index,
                title: "Loading Title...",
                description: "Loading description placeholder...",
                createdAt: Foundation.Date().ISO8601Format()
            )
        }
    }

    private var filteredNews: [NewsPayload] {
        viewModel.displayNews
    }

    private func loadMore() {
        guard viewModel.hasMore, !viewModel.isLoading, !isFetchingMore else { return }
        isFetchingMore = true
        let cursor = viewModel.nextCursor
        Task {
            await viewModel.fetchNews(isRefresh: false, nextCursor: cursor)
            isFetchingMore = false
        }
    }
}
