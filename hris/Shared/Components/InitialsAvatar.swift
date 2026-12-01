import SwiftUI

struct InitialsAvatar: View {
    let name: String
    let photo: String?
    var size: CGFloat = 28
    var ring: Color? = nil

    private static let palette: [UInt32] = [0x5E8BFF, 0xD6336C, 0x14A090, 0xF07A2E, 0x8B5CF6, 0x0598B5, 0x2E9B6E, 0x6A5ACD]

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
        .overlay {
            if let ring {
                Circle().stroke(ring, lineWidth: 2)
            }
        }
        .accessibilityHidden(true)
    }

    private var photoUrl: URL? {
        guard let photo, !photo.isEmpty, !photo.contains("placeholder") else { return nil }
        return URL(string: UrlHelper.photo(photo))
    }

    private var initials: some View {
        Text(Self.initials(of: name))
            .appFont(size * 0.36, weight: .bold)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(AppColors.white)
            .frame(width: size, height: size)
            .background(color, in: Circle())
    }

    private var color: Color {
        let sum = name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return Color(hex: Self.palette[abs(sum) % Self.palette.count])
    }

    static func initials(of name: String) -> String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
        let text = String(letters).uppercased()
        return text.isEmpty ? "?" : text
    }
}
