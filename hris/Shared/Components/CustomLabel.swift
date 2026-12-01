import SwiftUI

struct CustomLabel: View {
    let label: String
    var font: Font = AppTextStyles.label
    var color: Color = AppTextStyles.labelColor

    var body: some View {
        if label.contains("*") {
            Text("\(strippedLabel) \(Text("*").foregroundStyle(AppColors.red).bold())")
                .font(font)
                .foregroundStyle(color)
        } else {
            Text(label)
                .font(font)
                .foregroundStyle(color)
        }
    }

    private var strippedLabel: String {
        var stripped = label.replacingOccurrences(of: "*", with: "")
        while stripped.hasSuffix(" ") {
            stripped.removeLast()
        }
        return stripped
    }
}
