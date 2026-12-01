import SwiftUI

/// Sumber lampiran yang bisa dipilih dari form.
enum AttachmentSource {
    case camera
    case gallery
    case document
}

/// Bottom sheet pemilih sumber lampiran — pengganti confirmationDialog yang
/// di iOS 26 tampil sebagai popover menempel ke view sumbernya.
/// Pilihan dikembalikan lewat `selection`; jalankan aksinya di onDismiss sheet
/// agar tidak bentrok dengan presentasi modal berikutnya (kamera/galeri/file).
struct AttachmentSourceSheet: View {
    let title: String
    let options: [(source: AttachmentSource, icon: String, label: String)]
    @Binding var selection: AttachmentSource?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 8)

            ForEach(options, id: \.icon) { option in
                Button {
                    selection = option.source
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: option.icon)
                            .appFont(18)
                            .foregroundStyle(AppColors.primaryText)
                            .frame(width: 28)
                        Text(option.label)
                            .appFont(15, weight: .medium)
                            .foregroundStyle(AppColors.textTitle)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.pressable)
            }

            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .presentationDetents([.height(CGFloat(96 + options.count * 52))])
        .presentationDragIndicator(.visible)
    }
}
