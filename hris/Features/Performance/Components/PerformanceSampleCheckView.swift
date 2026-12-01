#if DEBUG
import SwiftUI

struct PerformanceSampleCheckView: View {
    private let failures = PerformanceSamples.selfCheck()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                failures.isEmpty ? "Decoding OK" : "Decoding failed: \(failures.count)",
                systemImage: failures.isEmpty ? "checkmark.seal.fill" : "xmark.octagon.fill"
            )
            .appFont(16, weight: .bold)
            .foregroundStyle(failures.isEmpty ? AppStatus.approved : AppColors.red)
            ForEach(failures, id: \.self) { failure in
                Text(failure)
                    .appFont(12, design: .monospaced)
                    .foregroundStyle(AppColors.textBody)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppColors.background)
    }
}

#Preview("Decoding check") {
    PerformanceSampleCheckView()
}
#endif
