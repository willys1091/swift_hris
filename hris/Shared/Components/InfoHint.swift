import SwiftUI

struct InfoHintItem: Identifiable, Hashable {
    var label: String?
    var text: String
    var highlight = false

    var id: String { "\(label ?? "")|\(text)" }
}

struct InfoHint<Content: View>: View {
    let title: String?
    let message: String
    var items: [InfoHintItem]
    private let label: Content
    private let hasLabel: Bool

    @State private var shown = false

    init(
        title: String? = nil,
        message: String,
        items: [InfoHintItem] = [],
        @ViewBuilder label: () -> Content
    ) {
        self.title = title
        self.message = message
        self.items = items
        self.label = label()
        hasLabel = Content.self != EmptyView.self
    }

    var body: some View {
        Button {
            shown = true
        } label: {
            HStack(spacing: 3) {
                label
                Image(systemName: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 32, minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .modifier(InfoHintAccessibility(hasLabel: hasLabel))
        .popover(isPresented: $shown) {
            InfoHintBubble(title: title, message: message, items: items)
                .presentationCompactAdaptation(.popover)
        }
    }
}

extension InfoHint where Content == EmptyView {
    init(title: String? = nil, message: String, items: [InfoHintItem] = []) {
        self.init(title: title, message: message, items: items) { EmptyView() }
    }
}

private struct InfoHintAccessibility: ViewModifier {
    let hasLabel: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if hasLabel {
            content.accessibilityHint(L10n.Performance.moreInfo)
        } else {
            content.accessibilityLabel(L10n.Performance.moreInfo)
        }
    }
}

private struct InfoHintBubble: View {
    let title: String?
    let message: String
    let items: [InfoHintItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            if !message.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.primary)
            }
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 2) {
                    if let label = item.label, !label.isEmpty {
                        Text(label)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                    Text(item.text)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(item.highlight ? 8 : 0)
                .background(
                    item.highlight ? AppColors.primary.opacity(0.1) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 8)
                )
                .padding(.top, 4)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: 272, alignment: .leading)
        .padding(14)
    }
}
