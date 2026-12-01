import SwiftUI

struct PerformanceAvatar: View {
    let name: String
    let photo: String?
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let url = photoUrl {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        initials
                    }
                }
            } else {
                initials
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }

    private var photoUrl: URL? {
        guard let photo, !photo.isEmpty else { return nil }
        return URL(string: UrlHelper.photo(photo))
    }

    private var initials: some View {
        Text(initialsText)
            .appFont(size * 0.36, weight: .bold)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(AppColors.primaryText)
            .frame(width: size, height: size)
            .background(AppColors.primary.opacity(0.12), in: Circle())
    }

    private var initialsText: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
        let text = String(letters).uppercased()
        return text.isEmpty ? "?" : text
    }
}
