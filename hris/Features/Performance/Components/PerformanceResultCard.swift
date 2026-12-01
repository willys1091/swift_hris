import SwiftUI

struct PerformanceResultCard: View {
    let result: PerformanceResult

    var body: some View {
        CustomCard {
            VStack(alignment: .leading, spacing: 12) {
                header
                Rectangle()
                    .fill(AppColors.grey.opacity(0.12))
                    .frame(height: 0.5)
                scoresRow
                footer
            }
            .padding(16)
        }
    }

    private var accent: Color {
        PerformanceStyle.classificationColor(result.classification, hex: result.classificationColor)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .appFont(20)
                .foregroundStyle(accent)
                .frame(width: 42, height: 42)
                .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(result.cycle?.name ?? L10n.Performance.resultTitle)
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(2)
                Text(PerformanceStyle.period(result.cycle?.periodStart, result.cycle?.periodEnd))
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                PerformanceClassificationBadge(
                    classification: result.classification,
                    label: result.classificationLabel,
                    colorHex: result.classificationColor
                )
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 2) {
                Text(PerformanceStyle.score(result.finalScore))
                    .appFont(22, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(accent)
                Text(L10n.Performance.finalScore)
                    .appFont(10)
                    .foregroundStyle(AppColors.grey)
            }
        }
    }

    private var scoresRow: some View {
        HStack(spacing: 12) {
            metric(L10n.Performance.behaviorScore, result.behaviorScore)
            metric(L10n.Performance.kpiScore, result.kpiScore)
            Spacer(minLength: 0)
        }
    }

    private func metric(_ label: String, _ value: Double?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label)
                .appFont(10)
                .foregroundStyle(AppColors.grey)
            Text(PerformanceStyle.score(value))
                .appFont(14, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(AppColors.textTitle)
        }
    }

    private var footer: some View {
        HStack(spacing: 6) {
            Image(systemName: result.isAcknowledged ? "checkmark.seal.fill" : "exclamationmark.circle")
                .appFont(12)
            Text(result.isAcknowledged ? L10n.Performance.acknowledged : L10n.Performance.notAcknowledged)
                .appFont(11, weight: .medium)
            Spacer(minLength: 0)
            if let publishedAt = result.publishedAt, !publishedAt.isEmpty {
                Text(L10n.Performance.publishedOn(DateFormatters.simple(publishedAt)))
                    .appFont(11)
                    .foregroundStyle(AppColors.grey)
            }
        }
        .foregroundStyle(result.isAcknowledged ? AppStatus.approved : AppColors.orange)
    }
}
