import SwiftUI
import UIKit

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    /// Warna yang mengikuti light/dark milik sistem, dipakai supaya seluruh token
    /// di AppColors punya pasangan gelap tanpa mengubah pemakainya.
    init(light: UInt32, dark: UInt32, opacity: Double = 1) {
        self.init(UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(Color(hex: value, opacity: opacity))
        })
    }
}

enum AppColors {
    /// Warna brand sebagai **latar** (tombol, navigation bar, penanda tanggal
    /// terpilih). Sengaja sama di light dan dark: teks putih di atasnya menjaga
    /// kontras 5,3:1, dan versi yang lebih terang justru menjatuhkannya ke 3,2:1.
    static let primary = Color(hex: 0x6A5ACD)

    /// Warna brand sebagai **teks/ikon** di atas permukaan app. Di sini yang
    /// berlawanan yang dibutuhkan: lebih gelap di light mode, lebih terang di
    /// dark mode — dua-duanya di atas 6,8:1.
    static let primaryText = Color(light: 0x5A4BAF, dark: 0xA79BFF)

    static let splashGradientTop = Color(hex: 0x7C6FE0)
    static let splashGradientMid = Color(hex: 0x5A4BAF)
    static let splashGradientBottom = Color(hex: 0x3A2878)
    static let splashAccentGlow = Color(hex: 0x9D8FFF)

    static let primaryLight = Color(hex: 0x7B68EE)
    static let primaryDark = Color(hex: 0x483D8B)

    static let background = Color(light: 0xF8F8FC, dark: 0x12122A)
    static let textTitle = Color(light: 0x1A1A2E, dark: 0xF2F2F5)
    static let textBody = Color(light: 0x6B6B8A, dark: 0xB4B4BE)
    static let grey = Color(light: 0x9E9E9E, dark: 0x8A8A94)

    /// Permukaan kartu. Dulu semua kartu memakai `white` langsung, sehingga di
    /// dark mode teks putih jatuh di atas kartu putih.
    static let surface = Color(light: 0xFFFFFF, dark: 0x1C1C32)
    static let border = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.07)
            : UIColor(Color(hex: 0xEEEDF6))
    })

    static let heroTop = Color(light: 0x4A3AA6, dark: 0x3F3290)
    static let heroMid = Color(light: 0x36287F, dark: 0x2E236C)
    static let heroBottom = Color(light: 0x221858, dark: 0x1D1548)
    static let heroGlow = Color(hex: 0x9D8FFF)
    static let heroSoft = Color(hex: 0xCFC8F5)
    static let heroLine = Color(hex: 0xC8BEFF, opacity: 0.24)
    static let heroRing = Color(hex: 0xDCD5FF)
    static let separator = Color(light: 0x000000, dark: 0xFFFFFF, opacity: 0.12)

    /// Tetap putih murni: dipakai sebagai foreground di atas warna brand
    /// (tombol primary, navigation bar), bukan sebagai permukaan.
    static let white = Color(hex: 0xFFFFFF)

    /// Lapisan putih di atas `.ultraThinMaterial` yang membentuk kartu "glass".
    /// Di light mode kekuatannya dipertahankan apa adanya; di dark mode putih
    /// sepekat itu mengembalikan kartu jadi terang, jadi dipangkas agar material
    /// gelap milik sistem yang terlihat.
    static func glass(_ strength: Double) -> Color {
        Color(UIColor { traits in
            let alpha = traits.userInterfaceStyle == .dark ? strength * 0.16 : strength
            return UIColor.white.withAlphaComponent(alpha)
        })
    }

    static let orange = Color(light: 0xFF9800, dark: 0xFFB44D)
    static let pink = Color(light: 0xE91E63, dark: 0xFF5C8A)
    static let red = Color(light: 0xF44336, dark: 0xFF6B5F)

    static let quickAttendance = Color(hex: 0x6A5ACD)
    static let quickLog = Color(hex: 0x5E8BFF)
    static let quickRequest = Color(hex: 0x36B37E)
    static let quickLeave = Color(hex: 0xFF8B3D)
    static let quickVisit = Color(hex: 0xE0457B)
    static let quickPerformance = Color(hex: 0x8B5CF6)
    static let quickMobile = Color(hex: 0x00B8D9)

    static let birthday = Color(hex: 0xE84393)

    static let categoryAnnouncement = Color(hex: 0x5E8BFF)
    static let categoryInformation = Color(hex: 0xF59E0B)
    static let categoryPolicy = Color(hex: 0x14B8A6)

    static func fromString(_ colorString: String?) -> Color {
        guard let colorString else { return primary }

        if colorString.hasPrefix("#") {
            let hexPart = String(colorString.dropFirst().prefix(6))
            guard let value = UInt32(hexPart, radix: 16) else { return primary }
            return Color(hex: value)
        }

        switch colorString.lowercased() {
        case "red": return Color(hex: 0xF44336)
        case "blue": return Color(hex: 0x2196F3)
        case "green": return Color(hex: 0x4CAF50)
        case "yellow": return Color(hex: 0xFFEB3B)
        case "orange": return Color(hex: 0xFF9800)
        case "purple": return Color(hex: 0x9C27B0)
        case "pink": return Color(hex: 0xE91E63)
        case "teal": return Color(hex: 0x009688)
        case "cyan": return Color(hex: 0x00BCD4)
        case "indigo": return Color(hex: 0x3F51B5)
        case "brown": return Color(hex: 0x795548)
        case "black": return Color(hex: 0x000000)
        case "white": return Color(hex: 0xFFFFFF)
        case "grey": return Color(hex: 0x9E9E9E)
        default: return primary
        }
    }
}
