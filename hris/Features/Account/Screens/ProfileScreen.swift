import SwiftUI

struct ProfileScreen: View {
    @Environment(AccountViewModel.self) private var viewModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
            .navigationTitle(L10n.AccountScreens.profileTitle)
            .navigationBarTitleDisplayMode(.inline)
            .plainBackButton()
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading || viewModel.userProfile == nil {
            ProgressView()
                .tint(AppColors.primaryText)
        } else if let profile = viewModel.userProfile {
            ScrollView {
                VStack(spacing: 24) {
                    header(profile)
                    sections(profile)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }

    private func header(_ profile: AccountPayload) -> some View {
        let name = profile.basic?.name ?? "-"
        return VStack(spacing: 0) {
            avatar(profile.basic?.photo, name: name)
            Text(name)
                .appFont(22, weight: .bold)
                .foregroundStyle(Color.white)
                .multilineTextAlignment(.center)
                .padding(.top, 14)
            if let designation = profile.job?.designationName, !designation.isEmpty {
                Text(designation.uppercased())
                    .appFont(10, weight: .heavy)
                    .tracking(0.5)
                    .foregroundStyle(AppColors.heroMid)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppColors.heroRing, in: RoundedRectangle(cornerRadius: 6))
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 18)
        .background(
            ZStack(alignment: .topTrailing) {
                LinearGradient(
                    stops: [
                        .init(color: AppColors.heroTop, location: 0),
                        .init(color: AppColors.heroMid, location: 0.6),
                        .init(color: AppColors.heroBottom, location: 1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RadialGradient(
                    colors: [AppColors.heroGlow.opacity(colorScheme == .dark ? 0.3 : 0.45), AppColors.heroGlow.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: 110
                )
                .frame(width: 220, height: 220)
                .offset(x: 60, y: -70)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: AppColors.heroMid.opacity(colorScheme == .dark ? 0 : 0.3), radius: 18, x: 0, y: 8)
    }

    private func avatar(_ photo: String?, name: String) -> some View {
        Group {
            if let photo, !photo.isEmpty {
                AsyncImage(url: URL(string: UrlHelper.photo(photo))) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        initials(name)
                    }
                }
            } else {
                initials(name)
            }
        }
        .frame(width: 96, height: 96)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(0.7), lineWidth: 3))
        .accessibilityHidden(true)
    }

    private func initials(_ name: String) -> some View {
        Text(InitialsAvatar.initials(of: name))
            .appFont(34, weight: .heavy)
            .foregroundStyle(AppColors.heroMid)
            .frame(width: 96, height: 96)
            .background(Color.white, in: Circle())
    }

    private func sections(_ profile: AccountPayload) -> some View {
        let basic = profile.basic
        let job = profile.job
        let personal = profile.personal
        let emergency = profile.emergency
        let size = profile.size
        let finance = profile.finance
        let fullAddress = [profile.address?.address1, profile.address?.address2]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")

        return VStack(alignment: .leading, spacing: 24) {
            infoSection(L10n.AccountScreens.personalInformation, icon: "person", rows: [
                AccountInfoRow(icon: "envelope.fill", label: L10n.AccountScreens.email, value: basic?.email ?? "-"),
                AccountInfoRow(icon: "phone.fill", label: L10n.AccountScreens.phone, value: basic?.phone ?? "-"),
                AccountInfoRow(icon: "birthday.cake.fill", label: L10n.AccountScreens.birthDate, value: DateFormatters.simple(personal?.birthDate)),
                AccountInfoRow(icon: "figure.stand", label: L10n.AccountScreens.gender, value: personal?.gender ?? "-"),
                AccountInfoRow(icon: "drop.fill", label: L10n.AccountScreens.bloodGroup, value: personal?.bloodGroup ?? "-")
            ])
            infoSection(L10n.AccountScreens.jobInformation, icon: "briefcase", rows: [
                AccountInfoRow(icon: "briefcase.fill", label: L10n.AccountScreens.department, value: job?.departmentName ?? "-"),
                AccountInfoRow(icon: "person.text.rectangle.fill", label: L10n.AccountScreens.position, value: job?.designationName ?? "-"),
                AccountInfoRow(icon: "calendar", label: L10n.AccountScreens.joinDate, value: DateFormatters.simple(job?.joinDate)),
                AccountInfoRow(icon: "person.2.fill", label: L10n.AccountScreens.reportingTo, value: job?.reportingToName ?? "-")
            ])
            infoSection(L10n.AccountScreens.addressIdentity, icon: "building.2", rows: [
                AccountInfoRow(
                    icon: "map.fill",
                    label: L10n.AccountScreens.address,
                    value: fullAddress.isEmpty ? "-" : fullAddress,
                    maxLines: 2
                )
            ])
            infoSection(L10n.AccountScreens.bankAccount, icon: "wallet.pass", rows: [
                AccountInfoRow(icon: "building.columns.fill", label: L10n.AccountScreens.bankName, value: finance?.bankName ?? "-"),
                AccountInfoRow(icon: "dollarsign.circle.fill", label: L10n.AccountScreens.accountNumber, value: finance?.bankAccount ?? "-")
            ])
            statsSection(L10n.AccountScreens.uniformBodyStats, items: [
                AccountStatTile(label: L10n.AccountScreens.height, value: "\(personal?.height ?? "-") cm", icon: "ruler.fill"),
                AccountStatTile(label: L10n.AccountScreens.weight, value: "\(personal?.weight ?? "-") kg", icon: "scalemass.fill"),
                AccountStatTile(label: L10n.AccountScreens.dress, value: size?.dress ?? "-", icon: "tshirt.fill"),
                AccountStatTile(label: L10n.AccountScreens.pants, value: size?.pants ?? "-", icon: "figure.arms.open"),
                AccountStatTile(label: L10n.AccountScreens.shoes, value: size?.shoes.map(String.init) ?? "-", icon: "bag.fill"),
                AccountStatTile(label: L10n.AccountScreens.blood, value: personal?.bloodGroup ?? "-", icon: "drop.halffull")
            ])
            infoSection(L10n.AccountScreens.emergencyContact, icon: "phone.circle", rows: [
                AccountInfoRow(icon: "person.fill", label: L10n.AccountScreens.name, value: emergency?.name ?? "-"),
                AccountInfoRow(icon: "figure.2.and.child.holdinghands", label: L10n.AccountScreens.relationship, value: emergency?.relationship ?? "-"),
                AccountInfoRow(icon: "phone.fill", label: L10n.AccountScreens.phone, value: emergency?.phone ?? "-")
            ])
            Spacer().frame(height: 16)
        }
    }

    private func infoSection(_ title: String, icon: String, rows: [AccountInfoRow]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title, icon: icon)
            AccountGlassCard(padding: 4) {
                VStack(spacing: 0) {
                    ForEach(rows.indices, id: \.self) { index in
                        rows[index]
                    }
                }
            }
        }
    }

    private func statsSection(_ title: String, items: [AccountStatTile]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title, icon: "figure.arms.open")
            AccountGlassCard(padding: 16) {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())],
                    spacing: 12
                ) {
                    ForEach(items.indices, id: \.self) { index in
                        items[index]
                    }
                }
            }
        }
    }

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .appFont(20)
                .foregroundStyle(AppColors.primaryText)
            Text(title)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
        }
    }
}
