import SwiftUI

enum NewsType: String, CaseIterable, Hashable {
    case news
    case information

    init(_ raw: String?) {
        let value = raw?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        self = NewsType(rawValue: value) ?? .news
    }

    var label: String {
        switch self {
        case .news: L10n.News.typeNews
        case .information: L10n.News.typeInformation
        }
    }

    var ink: Color {
        switch self {
        case .news: AppColors.categoryAnnouncement
        case .information: Color(light: 0xB45309, dark: 0xF59E0B)
        }
    }

    var color: Color {
        switch self {
        case .news: AppColors.categoryAnnouncement
        case .information: AppColors.categoryInformation
        }
    }
}
