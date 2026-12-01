import SwiftUI

struct TermConditionsScreen: View {
    private static var lastUpdated: String { L10n.AccountScreens.legalLastUpdatedDate }

    private static var sections: [AccountLegalSection] {
        [
            AccountLegalSection(
                title: L10n.AccountScreens.terms1Title,
                body: L10n.AccountScreens.terms1Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms2Title,
                body: L10n.AccountScreens.terms2Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms3Title,
                body: L10n.AccountScreens.terms3Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms4Title,
                body: L10n.AccountScreens.terms4Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms5Title,
                body: L10n.AccountScreens.terms5Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms6Title,
                body: L10n.AccountScreens.terms6Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms7Title,
                body: L10n.AccountScreens.terms7Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms8Title,
                body: L10n.AccountScreens.terms8Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms9Title,
                body: L10n.AccountScreens.terms9Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms10Title,
                body: L10n.AccountScreens.terms10Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms11Title,
                body: L10n.AccountScreens.terms11Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms12Title,
                body: L10n.AccountScreens.terms12Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms13Title,
                body: L10n.AccountScreens.terms13Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms14Title,
                body: L10n.AccountScreens.terms14Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms15Title,
                body: L10n.AccountScreens.terms15Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms16Title,
                body: L10n.AccountScreens.terms16Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms17Title,
                body: L10n.AccountScreens.terms17Body
            ),
            AccountLegalSection(
                title: L10n.AccountScreens.terms18Title,
                body: L10n.AccountScreens.terms18Body
            )
        ]
    }

    var body: some View {
        AccountLegalContent(lastUpdated: Self.lastUpdated, sections: Self.sections)
            .navigationTitle(L10n.Account.terms)
            .navigationBarTitleDisplayMode(.inline)
            .plainBackButton()
    }
}
