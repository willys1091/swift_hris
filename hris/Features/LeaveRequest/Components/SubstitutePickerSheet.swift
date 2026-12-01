import SwiftUI

struct SubstitutePickerSheet: View {
    @Environment(LeaveRequestViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    @Binding var selected: Substitute?

    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.substitutes) { item in
                    row(item)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 2, trailing: 16))
                }
                // baris sentinel: daftar pengganti dipaginasi cursor (limit 20),
                // minta halaman berikutnya saat baris ini terlihat
                if viewModel.substituteHasMore && !viewModel.substitutes.isEmpty {
                    HStack {
                        Spacer()
                        ProgressView().tint(AppColors.primaryText)
                        Spacer()
                    }
                    .padding(.vertical, 12)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .onAppear {
                        Task { await viewModel.fetchSubstitutes(keyword: searchText, isLoadMore: true) }
                    }
                }
            }
            .listStyle(.plain)
            // .always: tanpa ini, di dalam sheet kolom cari tersembunyi sampai list di-scroll.
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: L10n.LeaveRequest.searchByName
            )
            .navigationTitle(L10n.LeaveRequest.selectSubstitute)
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if viewModel.isLoadingSubstitute && viewModel.substitutes.isEmpty {
                    ProgressView()
                        .tint(AppColors.primaryText)
                } else if viewModel.substitutes.isEmpty {
                    Text(L10n.LeaveRequest.noSubstituteFound)
                        .appFont(14)
                        .foregroundStyle(AppColors.grey)
                }
            }
        }
        .presentationDetents([.fraction(0.7), .large])
        .presentationDragIndicator(.visible)
        .task {
            await viewModel.fetchSubstitutes()
        }
        .onChange(of: searchText) { _, newValue in
            Task { await viewModel.fetchSubstitutes(keyword: newValue) }
        }
    }

    private func row(_ item: Substitute) -> some View {
        let isSelected = selected?.id == item.id
        return Button {
            selected = item
            dismiss()
        } label: {
            HStack(spacing: 12) {
                avatar(item)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .appFont(14, weight: .semibold)
                        .foregroundStyle(AppColors.textTitle)
                    Text([item.designation, item.department].compactMap { $0 }.joined(separator: " • "))
                        .appFont(12)
                        .foregroundStyle(AppColors.textBody)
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

    private func avatar(_ item: Substitute) -> some View {
        Text(item.name.isEmpty ? "?" : String(item.name.prefix(1)).uppercased())
            .appFont(16, weight: .bold)
            .foregroundStyle(AppColors.primaryText)
            .frame(width: 40, height: 40)
            .background(AppColors.primary.opacity(0.1), in: Circle())
    }
}
