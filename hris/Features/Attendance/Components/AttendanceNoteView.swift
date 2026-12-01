import SwiftUI

struct AttendanceNoteView: View {
    let text: String
    var fontSize: CGFloat = 11
    var expandable = false

    @State private var expanded = false
    @State private var isTruncated = false

    private static let collapsedLines = 2

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            Image(systemName: "note.text")
                .appFont(fontSize + 1)
                .foregroundStyle(AppColors.grey)
            if expandable {
                VStack(alignment: .leading, spacing: 2) {
                    noteText(lineLimit: expanded ? nil : Self.collapsedLines)
                        .background { truncationProbe }
                    if isTruncated {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
                        } label: {
                            Text(expanded ? L10n.Common.showLess : L10n.Common.showMore)
                                .appFont(fontSize - 1, weight: .semibold)
                                .foregroundStyle(AppColors.primaryText)
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else {
                noteText(lineLimit: 1)
            }
        }
    }

    private func noteText(lineLimit: Int?) -> some View {
        Text(text)
            .appFont(fontSize)
            .foregroundStyle(AppColors.textBody)
            .lineLimit(lineLimit)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var truncationProbe: some View {
        ViewThatFits(in: .vertical) {
            Text(text)
                .appFont(fontSize)
                .hidden()
            Color.clear
                .onAppear { if !isTruncated { isTruncated = true } }
        }
    }
}
