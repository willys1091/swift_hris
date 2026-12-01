import SwiftUI

struct TeamMemberSheet: View {
    let member: TeamMember
    let today: String

    @Environment(\.openURL) private var openURL
    @Environment(\.colorScheme) private var colorScheme
    @State private var showOpenFailed = false

    private static let whatsappColor = Color(hex: 0x25D366)
    private static let emailColor = Color(light: 0x0598B5, dark: 0x33CFEA)

    private struct ContactAction: Identifiable {
        let id: String
        let title: String
        let icon: String
        let color: Color
        let url: URL
    }

    private struct InfoRow: Identifiable {
        let id: String
        let icon: String
        let tint: Color
        let title: String
        let value: String
        var selectable = false
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                actions
                    .padding(.top, 20)
                infoCard
            }
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(AppColors.background)
        .presentationBackground(AppColors.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .customSnackbar(message: L10n.Team.openFailed, type: .error, isPresented: $showOpenFailed)
    }

    private var header: some View {
        VStack(spacing: 0) {
            TeamStatusAvatar(member: member, size: 76, indicator: .ring)
            Text(member.name)
                .appFont(20, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
                .accessibilityAddTraits(.isHeader)
            if let subtitle = member.subtitle {
                Text(subtitle)
                    .appFont(14)
                    .foregroundStyle(AppColors.textBody)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            if let branch = member.branch {
                HStack(spacing: 5) {
                    Image(systemName: "building.2")
                        .appFont(11, weight: .semibold)
                        .accessibilityHidden(true)
                    Text(branch)
                        .appFont(12)
                }
                .foregroundStyle(AppColors.textBody)
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var actions: some View {
        let items = contactActions
        if items.isEmpty {
            Text(L10n.Team.noContact)
                .appFont(13)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
        } else {
            HStack(alignment: .top, spacing: 12) {
                ForEach(items) { item in
                    actionButton(item)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func actionButton(_ item: ContactAction) -> some View {
        Button {
            openURL(item.url) { accepted in
                if !accepted { showOpenFailed = true }
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: item.icon)
                    .appFont(20, weight: .semibold)
                    .foregroundStyle(AppColors.white)
                    .frame(width: 52, height: 52)
                    .background(item.color, in: Circle())
                    .accessibilityHidden(true)
                Text(item.title)
                    .appFont(12, weight: .medium)
                    .foregroundStyle(AppColors.textBody)
                    .lineLimit(1)
            }
            .frame(minWidth: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(item.title)
    }

    private var contactActions: [ContactAction] {
        var items: [ContactAction] = []
        if let url = member.callURL {
            items.append(ContactAction(id: "call", title: L10n.Team.actionCall, icon: "phone.fill", color: AppColors.primary, url: url))
        }
        if let url = member.whatsappURL {
            items.append(ContactAction(id: "whatsapp", title: L10n.Team.actionWhatsApp, icon: "message.fill", color: Self.whatsappColor, url: url))
        }
        if let url = member.emailURL {
            items.append(ContactAction(id: "email", title: L10n.Team.actionEmail, icon: "envelope.fill", color: Self.emailColor, url: url))
        }
        return items
    }

    @ViewBuilder
    private var infoCard: some View {
        let rows = infoRows
        if !rows.isEmpty {
            infoList(rows)
                .padding(.top, 20)
        }
    }

    private func infoList(_ rows: [InfoRow]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 {
                    Rectangle()
                        .fill(AppColors.border)
                        .frame(height: 1)
                        .padding(.leading, 58)
                }
                infoRow(row)
            }
        }
        .hrisCard()
    }

    private func infoRow(_ row: InfoRow) -> some View {
        HStack(spacing: 12) {
            Image(systemName: row.icon)
                .appFont(14, weight: .semibold)
                .foregroundStyle(row.tint)
                .frame(width: 32, height: 32)
                .background(row.tint.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 9))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                infoValue(row)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func infoValue(_ row: InfoRow) -> some View {
        let text = Text(row.value)
            .appFont(14, weight: .semibold)
            .foregroundStyle(AppColors.textTitle)
            .fixedSize(horizontal: false, vertical: true)
        if row.selectable {
            text.textSelection(.enabled)
        } else {
            text
        }
    }

    private var infoRows: [InfoRow] {
        var rows: [InfoRow] = []
        if let leave = member.leaveDetail(today: today) {
            rows.append(InfoRow(id: "leave", icon: TeamLeave.icon, tint: TeamLeave.color, title: L10n.Team.rowToday, value: leave))
        }
        if let birthday = member.birthdayText {
            rows.append(InfoRow(id: "birthday", icon: "birthday.cake.fill", tint: AppColors.birthday, title: L10n.Team.rowBirthday, value: birthday))
        }
        if let phone = member.phone {
            rows.append(InfoRow(id: "phone", icon: "phone.fill", tint: AppColors.primaryText, title: L10n.Team.rowPhone, value: phone, selectable: true))
        }
        if let email = member.email {
            rows.append(InfoRow(id: "email", icon: "envelope.fill", tint: Self.emailColor, title: L10n.Team.rowEmail, value: email, selectable: true))
        }
        return rows
    }
}
