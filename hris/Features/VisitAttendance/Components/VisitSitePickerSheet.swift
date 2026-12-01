import SwiftUI

struct VisitSitePickerSheet: View {
    @Environment(VisitAttendanceViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @Binding var selected: VisitSite?

    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List(viewModel.sites) { item in
                row(item)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 2, trailing: 16))
            }
            .listStyle(.plain)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: L10n.VisitAttendance.searchSite
            )
            .navigationTitle(L10n.VisitAttendance.selectSite)
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if viewModel.isLoadingSite && viewModel.sites.isEmpty {
                    ProgressView()
                        .tint(AppColors.primaryText)
                } else if viewModel.sites.isEmpty {
                    Text(L10n.VisitAttendance.noSiteFound)
                        .appFont(14)
                        .foregroundStyle(AppColors.grey)
                }
            }
        }
        .presentationDetents([.fraction(0.7), .large])
        .presentationDragIndicator(.visible)
        .task {
            await viewModel.fetchSites()
        }
        .onChange(of: searchText) { _, newValue in
            Task { await viewModel.fetchSites(keyword: newValue) }
        }
    }

    private func row(_ item: VisitSite) -> some View {
        let isSelected = selected?.id == item.id
        return Button {
            selected = item
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "mappin.circle.fill")
                    .appFont(20)
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 40, height: 40)
                    .background(AppColors.primary.opacity(0.1), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .appFont(14, weight: .semibold)
                        .foregroundStyle(AppColors.textTitle)
                    if !item.address.isEmpty {
                        Text(item.address)
                            .appFont(12)
                            .foregroundStyle(AppColors.textBody)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .appFont(22)
                        .foregroundStyle(AppColors.primaryText)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                isSelected ? AppColors.primary.opacity(0.08) : Color.clear,
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
        .buttonStyle(.pressable)
    }
}
