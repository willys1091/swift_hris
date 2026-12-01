import SwiftUI

struct ScoreSelector: View {
    let value: Int?
    let options: [PerformanceScaleOption]
    var isEnabled = true
    var isMissing = false
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(options) { option in
                chip(option)
            }
        }
    }

    private func chip(_ option: PerformanceScaleOption) -> some View {
        let isSelected = value == option.value
        let label = L10n.Performance.scale(option.value, fallback: option.label)
        let color = PerformanceStyle.scaleColor(option.value)
        return Button {
            guard !isSelected else { return }
            onSelect(option.value)
        } label: {
            VStack(spacing: 4) {
                Text("\(option.value)")
                    .appFont(15, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(isSelected ? AppColors.white : AppColors.textTitle)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? color : AppColors.surface, in: Capsule())
                    .overlay(Capsule().stroke(borderColor(isSelected, color: color), lineWidth: isSelected ? 0 : 1))
                Text(label)
                    .appFont(10, weight: isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? color : AppColors.grey)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .disabled(!isEnabled)
        .opacity(!isEnabled && !isSelected ? 0.45 : 1)
        .accessibilityLabel("\(option.value), \(label)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func borderColor(_ isSelected: Bool, color: Color) -> Color {
        if isSelected { return color }
        return isMissing ? AppColors.red.opacity(0.7) : AppColors.grey.opacity(0.3)
    }
}
