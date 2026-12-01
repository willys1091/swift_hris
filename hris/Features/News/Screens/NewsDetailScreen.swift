import SwiftUI

struct NewsDetailScreen: View {
    let newsItem: [String: String?]

    /// Gambar lampirannya gagal dimuat (berkas hilang di server, URL
    /// kedaluwarsa, atau jaringan). Kotak gambar yang rusak tidak dibiarkan
    /// tampil; lampirannya turun jadi baris biasa di bawah isi supaya tetap
    /// terlihat ada dan masih bisa dicoba dibuka.
    @State private var imageFailed = false

    init(newsItem: [String: String?]) {
        self.newsItem = newsItem
    }

    init(news: NewsPayload) {
        var item = news.toJson()
        item["date"] = DashboardNewsCard.formattedDate(news.createdAt)
        item["category"] = news.newsType.label
        item["description"] = DashboardNewsCard.cleanDescription(news.description)
        self.init(newsItem: item)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                headerRow
                Text(title)
                    .appFont(24, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .padding(.top, 20)
                imageSection
                Text(descriptionText)
                    .appFont(15)
                    .foregroundStyle(AppColors.textBody)
                    .lineSpacing(9)
                    .padding(.top, 20)
                fileSection
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.News.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
    }

    private var headerRow: some View {
        HStack {
            Text(dateText)
                .appFont(12)
                .foregroundStyle(AppColors.grey)
            Spacer()
            NewsCategoryBadge(type: NewsType(value("type")), label: category)
        }
    }

    /// Lampiran berita. Server mengirim satu URL siap pakai; susunannya sama
    /// dengan halaman berita di web: gambar tampil langsung di bawah judul,
    /// berkas lain (PDF) jadi baris "Lihat lampiran" di bawah isi.
    private var attachment: AttachmentItem? {
        AttachmentItem(label: L10n.Core.attachment, path: value("file"))
    }

    /// URL gambar yang ditampilkan langsung; nil bila lampirannya bukan gambar,
    /// URL-nya tidak terbaca, atau gambarnya gagal dimuat.
    private var imageURL: URL? {
        guard !imageFailed, let attachment, AttachmentRow.isImage(attachment.urlString) else { return nil }
        return URL(string: attachment.urlString)
    }

    @ViewBuilder
    private var imageSection: some View {
        if let url = imageURL {
            // Ketuk = buka gambar utuhnya di browser: pratinjau ini dipotong
            // setinggi 220, sedangkan lampiran berita sering berupa poster.
            Link(destination: url) {
                // Color.clear yang menentukan ukurannya; gambar scaledToFill
                // yang ditaruh langsung akan mendorong lebar halaman.
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .overlay {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let loaded):
                                loaded
                                    .resizable()
                                    .scaledToFill()
                            case .failure:
                                imageFallback
                                    .onAppear { imageFailed = true }
                            default:
                                imageLoading
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    // Area ketuknya kotak ini saja, bukan bagian gambar yang
                    // terpotong di luar kotak.
                    .contentShape(RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("\(L10n.Core.attachment), \(L10n.Core.viewAttachment)")
            .padding(.top, 20)
        }
    }

    @ViewBuilder
    private var fileSection: some View {
        // Semua lampiran yang tidak sedang tampil sebagai gambar: PDF, gambar
        // yang gagal dimuat, dan URL yang tidak terbaca.
        if let attachment, imageURL == nil {
            AttachmentSection(items: [attachment])
        }
    }

    private var imageLoading: some View {
        ZStack {
            AppColors.grey.opacity(0.15)
            ProgressView()
                .tint(AppColors.primaryText)
        }
    }

    private var imageFallback: some View {
        ZStack {
            AppColors.grey.opacity(0.15)
            Image(systemName: "photo")
                .appFont(32)
                .foregroundStyle(AppColors.grey)
        }
    }

    private var category: String? {
        guard let category = value("category"), !category.isEmpty else { return nil }
        return category
    }

    private var dateText: String {
        value("date") ?? ""
    }

    private var title: String {
        value("title") ?? L10n.News.noTitle
    }

    private var descriptionText: String {
        value("description") ?? L10n.News.noContent
    }

    private func value(_ key: String) -> String? {
        newsItem[key] ?? nil
    }
}
