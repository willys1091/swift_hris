import Foundation

enum Validators {
    static func validateEmail(_ value: String?) -> String? {
        guard let value, !value.isEmpty else {
            return L10n.Core.emailRequired
        }
        let pattern = "^[\\w-\\.]+@([\\w-]+\\.)+[\\w-]{2,4}$"
        guard value.range(of: pattern, options: .regularExpression) != nil else {
            return L10n.Core.emailInvalid
        }
        return nil
    }

    static func validatePassword(_ value: String?) -> String? {
        guard let value, !value.isEmpty else {
            return L10n.Core.passwordRequired
        }
        guard value.count >= 6 else {
            return L10n.Core.passwordMinLength
        }
        return nil
    }

    static func validateRequired(_ value: String?, _ fieldName: String) -> String? {
        guard let value, !value.isEmpty else {
            return L10n.Core.fieldRequired(fieldName)
        }
        return nil
    }
}
