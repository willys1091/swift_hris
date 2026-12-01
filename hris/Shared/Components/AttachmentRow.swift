import SwiftUI

/// Satu lampiran yang bisa dibuka: label barisnya + URL dari server.
struct AttachmentItem: Identifiable, Hashable {
    let label: String
    let urlString: String

    var id: String { "\(label)|\(urlString)" }

    /// Bikin item hanya kalau server benar-benar mengirim lampiran. Backend
    /// mengirim `null` saat kosong, tapi beberapa payload lama mengirim "-".
    init?(label: String, path: String?) {
        guard let path, !path.isEmpty, path != "-" else { return nil }
        self.label = label
        self.urlString = path
    }
}

/// Baris lampiran seragam untuk semua layar detail (approval, cuti, koreksi
/// absensi, klaim): thumbnail untuk gambar, ikon dokumen untuk PDF/lainnya,
/// dan tap membuka berkasnya di browser.
///
/// Dipakai bersama supaya perilakunya tidak lagi berbeda per layar — sebelum
/// ini ada tiga salinan dengan perilaku beda dan dua layar yang lampirannya
/// cuma teks mati.
///
/// URL dari API sudah absolut (`https://.../upload/...`). `UrlHelper.photo`
/// sengaja TIDAK dipakai di sini: base-nya `/storage`, yang bukan tempat
/// lampiran disimpan di hris2.
struct AttachmentRow: View {
    let item: AttachmentItem

    private var url: URL? { URL(string: item.urlString) }

    var body: some View {
        if let url {
            Link(destination: url) {
                content(actionText: L10n.Core.viewAttachment, isOpenable: true)
            }
            .buttonStyle(.pressable)
            .accessibilityLabel("\(item.label), \(L10n.Core.viewAttachment)")
        } else {
            // Jangan hilang tanpa jejak: kalau URL-nya tidak bisa dibaca,
            // lampirannya tetap diberitahukan ada.
            content(actionText: L10n.Core.attachmentUnavailable, isOpenable: false)
        }
    }

    private func content(actionText: String, isOpenable: Bool) -> some View {
        HStack(spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 2) {
                Text(item.label)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                Text(actionText)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(isOpenable ? AppColors.primaryText : AppColors.grey)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isOpenable {
                Image(systemName: "arrow.up.right.square")
                    .appFont(16)
                    .foregroundStyle(AppColors.grey)
            }
        }
    }

    @ViewBuilder
    private var thumbnail: some View {
        if Self.isImage(item.urlString), let url {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Image(systemName: "photo")
                        .appFont(16)
                        .foregroundStyle(AppColors.grey)
                default:
                    ProgressView().tint(AppColors.grey)
                }
            }
            .frame(width: 44, height: 44)
            .background(AppColors.background)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            Image(systemName: "doc.fill")
                .appFont(18)
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .background(AppColors.background)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    /// Query string dibuang dulu; ekstensi yang tidak dikenal dianggap dokumen
    /// (lampiran cuti bisa PDF).
    static func isImage(_ path: String) -> Bool {
        let withoutQuery = path.components(separatedBy: "?").first ?? path
        let ext = (withoutQuery.components(separatedBy: ".").last ?? "").lowercased()
        return ["jpg", "jpeg", "png", "heic", "heif", "webp", "gif"].contains(ext)
    }
}

/// Kartu "Lampiran" berisi beberapa baris lampiran, dipisah garis tipis.
/// Untuk layar yang lampirannya berdiri sendiri (detail approval).
struct AttachmentSection: View {
    let items: [AttachmentItem]

    var body: some View {
        if !items.isEmpty {
            Text(L10n.Core.attachments)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 24)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        Rectangle()
                            .fill(AppColors.grey.opacity(0.12))
                            .frame(height: 1)
                            .padding(.vertical, 12)
                    }
                    AttachmentRow(item: item)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .hrisCard()
            .padding(.top, 10)
        }
    }
}
