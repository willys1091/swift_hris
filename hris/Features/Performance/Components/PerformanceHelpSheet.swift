import SwiftUI

struct PerformanceHelpSection: Identifiable, Hashable {
    var title: String?
    var items: [InfoHintItem]

    var id: String { (title ?? "") + items.map(\.id).joined(separator: "#") }
}

struct PerformanceHelpSheet: View {
    let title: String
    var lead: String?
    let sections: [PerformanceHelpSection]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(title)
                    .appFont(17, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .accessibilityAddTraits(.isHeader)
                if let lead, !lead.isEmpty {
                    Text(lead)
                        .appFont(14)
                        .foregroundStyle(AppColors.textBody)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(sections) { section in
                    sectionView(section)
                }
            }
            .padding(EdgeInsets(top: 24, leading: 20, bottom: 24, trailing: 20))
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(AppColors.surface)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func sectionView(_ section: PerformanceHelpSection) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title = section.title, !title.isEmpty {
                Text(title)
                    .appFont(13, weight: .bold)
                    .foregroundStyle(AppColors.primaryText)
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(section.items) { item in
                itemView(item)
            }
        }
    }

    private func itemView(_ item: InfoHintItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if let label = item.label, !label.isEmpty {
                Text(label)
                    .appFont(11, weight: .bold)
                    .foregroundStyle(item.highlight ? AppColors.white : AppColors.primaryText)
                    .padding(.horizontal, item.highlight ? 8 : 0)
                    .padding(.vertical, item.highlight ? 3 : 0)
                    .background(item.highlight ? AppColors.primary : Color.clear, in: Capsule())
            }
            Text(item.text)
                .appFont(13, weight: item.highlight ? .semibold : .regular)
                .foregroundStyle(AppColors.textTitle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(item.highlight ? 12 : 0)
        .background(
            item.highlight ? AppColors.primary.opacity(0.1) : Color.clear,
            in: RoundedRectangle(cornerRadius: 12)
        )
        .accessibilityElement(children: .combine)
    }
}

struct PerformanceHelpButton<Label: View>: View {
    let title: String
    var lead: String?
    let sections: [PerformanceHelpSection]
    var accessibilityHint: String?
    private let label: Label
    private let hasLabel: Bool

    @State private var shown = false

    init(
        title: String,
        lead: String? = nil,
        sections: [PerformanceHelpSection],
        accessibilityHint: String? = nil,
        @ViewBuilder label: () -> Label
    ) {
        self.title = title
        self.lead = lead
        self.sections = sections
        self.accessibilityHint = accessibilityHint
        self.label = label()
        hasLabel = Label.self != EmptyView.self
    }

    var body: some View {
        Button {
            shown = true
        } label: {
            HStack(spacing: 4) {
                label
                Image(systemName: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 32, minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .modifier(PerformanceHelpAccessibility(hasLabel: hasLabel, hint: accessibilityHint))
        .sheet(isPresented: $shown) {
            PerformanceHelpSheet(title: title, lead: lead, sections: sections)
        }
    }
}

extension PerformanceHelpButton where Label == EmptyView {
    init(title: String, lead: String? = nil, sections: [PerformanceHelpSection], accessibilityHint: String? = nil) {
        self.init(title: title, lead: lead, sections: sections, accessibilityHint: accessibilityHint) { EmptyView() }
    }
}

private struct PerformanceHelpAccessibility: ViewModifier {
    let hasLabel: Bool
    let hint: String?

    @ViewBuilder
    func body(content: Content) -> some View {
        if hasLabel {
            content.accessibilityHint(hint ?? L10n.Performance.moreInfo)
        } else {
            content
                .accessibilityLabel(L10n.Performance.moreInfo)
                .accessibilityHint(hint ?? "")
        }
    }
}
