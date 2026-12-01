import SwiftUI

enum AppTextStyles {
    static let h1 = Font.system(size: 30, weight: .bold)
    static let h1Color = AppColors.textTitle

    static let h2 = Font.system(size: 22, weight: .bold)
    static let h2Color = AppColors.textTitle

    static let h3 = Font.system(size: 18, weight: .bold)
    static let h3Color = AppColors.textTitle

    static let body = Font.system(size: 14)
    static let bodyColor = AppColors.textBody

    static let caption = Font.system(size: 12)
    static let captionColor = AppColors.grey

    static let button = Font.system(size: 16, weight: .semibold)
    static let buttonColor = AppColors.white

    static let label = Font.system(size: 14, weight: .medium)
    static let labelColor = AppColors.textTitle

    static let small = Font.system(size: 11)
    static let smallColor = AppColors.textBody
}
