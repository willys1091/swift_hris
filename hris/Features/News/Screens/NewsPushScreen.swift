import SwiftUI

struct NewsRoute: Hashable {
    let id: Int
}

struct NewsPushScreen: View {
    let newsId: Int

    @Environment(NewsViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    @State private var news: NewsPayload?

    var body: some View {
        if let news {
            NewsDetailScreen(news: news)
        } else {
            ProgressView()
                .tint(AppColors.primaryText)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppColors.background)
                .navigationTitle(L10n.News.detailTitle)
                .navigationBarTitleDisplayMode(.inline)
                .plainBackButton()
                .task {
                    let loaded = await viewModel.fetchNewsDetail(id: newsId)
                    guard !Task.isCancelled else { return }
                    if let loaded {
                        news = loaded
                    } else {
                        dismiss()
                    }
                }
        }
    }
}
