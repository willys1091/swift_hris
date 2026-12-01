import SwiftUI

struct AccountScreen: View {
    @Environment(AccountViewModel.self) private var viewModel
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(LanguageManager.self) private var languageManager
    @AppStorage(AppAppearance.storageKey) private var appearance = AppAppearance.system.rawValue
    @Environment(ModuleAccessViewModel.self) private var moduleAccessViewModel
    @Environment(\.colorScheme) private var colorScheme

    @State private var showLogoutDialog = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(L10n.Account.title)
                    .appFont(26, weight: .heavy)
                    .foregroundStyle(AppColors.textTitle)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.leading, 4)
                profileCard
                    .padding(.top, 14)
                section(L10n.Account.sectionAccount) {
                    menuLink(icon: "person.fill", tint: AppColors.primaryText, title: L10n.Account.myProfile) { ProfileScreen() }
                    rowDivider
                    menuLink(icon: "lock.fill", tint: Color(light: 0xB57B00, dark: 0xFFC56B), title: L10n.Account.changePassword) { ChangePasswordScreen() }
                }
                section(L10n.Account.sectionSettings) {
                    languageRow
                    rowDivider
                    appearanceRow
                }
                section(L10n.Account.sectionHelp) {
                    menuLink(icon: "questionmark.circle.fill", tint: Color(light: 0x2E7D32, dark: 0x6FD39E), title: L10n.Account.faq) { FaqScreen() }
                    rowDivider
                    menuLink(icon: "doc.text.fill", tint: Color(light: 0x5C6BC0, dark: 0x9FA8DA), title: L10n.Account.terms) { TermConditionsScreen() }
                    rowDivider
                    menuLink(icon: "checkmark.shield.fill", tint: Color(light: 0xF57C00, dark: 0xFFB74D), title: L10n.Account.privacy) { PrivacyPolicyScreen() }
                }
                logoutButton
                    .padding(.top, 20)
                versionText
                    .padding(.top, 20)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(AppColors.background)
        .hrisRootToolbar()
        .alert(L10n.Account.logout, isPresented: $showLogoutDialog) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Common.yes) {
                moduleAccessViewModel.clear()
                authViewModel.logout()
            }
        } message: {
            Text(L10n.Account.logoutConfirm)
        }
        .task { await viewModel.fetchProfile() }
    }

    private var profile: AccountPayload? {
        viewModel.userProfile
    }

    private var displayName: String {
        profile?.basic?.name ?? authViewModel.currentUser?.name ?? L10n.Common.loading
    }

    private var appVersion: String {
        guard let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String else {
            return "..."
        }
        return "v\(version)"
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                avatar
                VStack(alignment: .leading, spacing: 3) {
                    Text(displayName)
                        .appFont(19, weight: .bold)
                        .foregroundStyle(Color.white)
                        .lineLimit(2)
                    if let email = profile?.basic?.email ?? authViewModel.currentUser?.email, !email.isEmpty {
                        Text(email)
                            .appFont(13)
                            .foregroundStyle(AppColors.heroSoft)
                            .lineLimit(1)
                    }
                    if let designation = profile?.job?.designationName, !designation.isEmpty {
                        Text(designation.uppercased())
                            .appFont(10, weight: .heavy)
                            .tracking(0.5)
                            .foregroundStyle(AppColors.heroMid)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(AppColors.heroRing, in: RoundedRectangle(cornerRadius: 6))
                            .padding(.top, 3)
                    }
                }
                Spacer(minLength: 0)
            }
            Rectangle()
                .fill(AppColors.heroLine)
                .frame(height: 1)
                .padding(.vertical, 14)
            HStack(alignment: .top, spacing: 12) {
                fact(L10n.Account.factDepartment, profile?.job?.departmentName)
                fact(L10n.Account.factBranch, profile?.job?.branchName)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(heroBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(colorScheme == .dark ? 0.07 : 0), lineWidth: 1)
        )
        .shadow(color: AppColors.heroMid.opacity(colorScheme == .dark ? 0 : 0.3), radius: 18, x: 0, y: 8)
        .redacted(reason: profile == nil && viewModel.isLoading ? .placeholder : [])
    }

    private var avatar: some View {
        Group {
            if let photo = profile?.basic?.photo, !photo.isEmpty {
                AsyncImage(url: URL(string: UrlHelper.photo(photo))) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        initials
                    }
                }
            } else {
                initials
            }
        }
        .frame(width: 58, height: 58)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 2))
        .accessibilityHidden(true)
    }

    private var initials: some View {
        Text(InitialsAvatar.initials(of: displayName))
            .appFont(21, weight: .heavy)
            .foregroundStyle(AppColors.heroMid)
            .frame(width: 58, height: 58)
            .background(Color.white, in: Circle())
    }

    private func fact(_ label: String, _ value: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .appFont(10, weight: .semibold)
                .tracking(0.6)
                .foregroundStyle(AppColors.heroSoft)
            Text(value.flatMap { $0.isEmpty ? nil : $0 } ?? "\u{2014}")
                .appFont(13, weight: .semibold)
                .foregroundStyle(Color.white)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var heroBackground: some View {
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
    }

    private func section(_ title: String, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .appFont(11, weight: .bold)
                .tracking(0.8)
                .foregroundStyle(AppColors.textBody)
                .padding(.leading, 4)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0, content: rows)
                .hrisCard()
        }
        .padding(.top, 20)
    }

    private func rowIcon(_ icon: String, tint: Color) -> some View {
        Image(systemName: icon)
            .appFont(15, weight: .semibold)
            .foregroundStyle(tint)
            .frame(width: 34, height: 34)
            .background(tint.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 10))
    }

    private func menuLink(
        icon: String,
        tint: Color,
        title: String,
        @ViewBuilder destination: () -> some View
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 12) {
                rowIcon(icon, tint: tint)
                Text(title)
                    .appFont(15, weight: .medium)
                    .foregroundStyle(AppColors.textTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.grey.opacity(0.6))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
    }

    private var languageRow: some View {
        HStack(spacing: 12) {
            rowIcon("globe", tint: Color(light: 0x0288D1, dark: 0x4FC3F7))
            Text(L10n.Account.language)
                .appFont(15, weight: .medium)
                .foregroundStyle(AppColors.textTitle)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 2) {
                ForEach(AppLanguage.allCases, id: \.rawValue) { lang in
                    let selected = languageManager.language == lang
                    Button {
                        languageManager.language = lang
                    } label: {
                        Text(lang.rawValue.uppercased())
                            .appFont(12, weight: .bold)
                            .foregroundStyle(selected ? AppColors.white : AppColors.textBody)
                            .frame(minWidth: 40, minHeight: 28)
                            .background(selected ? AppColors.primary : Color.clear, in: RoundedRectangle(cornerRadius: 8))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(lang.displayName)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(2)
            .background(AppColors.primary.opacity(colorScheme == .dark ? 0.16 : 0.07), in: RoundedRectangle(cornerRadius: 10))
            .sensoryFeedback(.selection, trigger: languageManager.language)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var appearanceRow: some View {
        HStack(spacing: 12) {
            rowIcon("paintpalette.fill", tint: Color(light: 0x8E24AA, dark: 0xCE93D8))
            Text(L10n.Account.appearance)
                .appFont(15, weight: .medium)
                .foregroundStyle(AppColors.textTitle)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 2) {
                ForEach(AppAppearance.allCases, id: \.rawValue) { option in
                    let selected = appearance == option.rawValue
                    Button {
                        appearance = option.rawValue
                    } label: {
                        Image(systemName: option.icon)
                            .appFont(13, weight: .semibold)
                            .foregroundStyle(selected ? AppColors.white : AppColors.textBody)
                            .frame(minWidth: 40, minHeight: 28)
                            .background(selected ? AppColors.primary : Color.clear, in: RoundedRectangle(cornerRadius: 8))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.label)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(2)
            .background(AppColors.primary.opacity(colorScheme == .dark ? 0.16 : 0.07), in: RoundedRectangle(cornerRadius: 10))
            .sensoryFeedback(.selection, trigger: appearance)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(height: 1)
            .padding(.leading, 60)
    }

    private var logoutButton: some View {
        Button {
            showLogoutDialog = true
        } label: {
            HStack(spacing: 12) {
                rowIcon("rectangle.portrait.and.arrow.right", tint: AppColors.red)
                Text(L10n.Account.logout)
                    .appFont(15, weight: .semibold)
                    .foregroundStyle(AppColors.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .hrisCard()
        }
        .buttonStyle(.pressable)
    }

    private var versionText: some View {
        Text(appVersion)
            .appFont(11, weight: .medium)
            .foregroundStyle(AppColors.textBody.opacity(0.6))
            .frame(maxWidth: .infinity)
    }
}
