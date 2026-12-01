import SwiftUI

struct PrivacyPolicyScreen: View {
    private static var lastUpdated: String { L10n.AccountScreens.legalLastUpdatedDate }

    private static var sections: [AccountLegalSection] {
        [
            AccountLegalSection(
                title: L10n.AccountScreens.privacy1Title,
                body: L10n.AccountScreens.privacy1Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy2Title,
                body: L10n.AccountScreens.privacy2Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy3Title,
                body: L10n.AccountScreens.privacy3Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy4Title,
                body: L10n.AccountScreens.privacy4Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy5Title,
                body: L10n.AccountScreens.privacy5Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy6Title,
                body: L10n.AccountScreens.privacy6Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy7Title,
                body: L10n.AccountScreens.privacy7Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy8Title,
                body: L10n.AccountScreens.privacy8Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy9Title,
                body: L10n.AccountScreens.privacy9Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy10Title,
                body: L10n.AccountScreens.privacy10Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.privacy11Title,
                body: L10n.AccountScreens.privacy11Body
            )
        ]
    }

    var body: some View {
        AccountLegalContent(lastUpdated: Self.lastUpdated, sections: Self.sections)
            .navigationTitle(L10n.AccountScreens.privacyTitle)
            .navigationBarTitleDisplayMode(.inline)
            .plainBackButton()
    }
}
