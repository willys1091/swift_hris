import Foundation
import Security

final class StorageService: @unchecked Sendable {
    private let defaults = UserDefaults.standard

    // Keychain service scope (kSecAttrService) shared by every stored item.
    private let service = Bundle.main.bundleIdentifier ?? "app.aglift.hris"

    // Fixed kSecAttrAccount per stored item.
    private let tokenAccount = "auth_token"
    private let userAccount = "user_data"

    // Legacy UserDefaults keys, purged once after moving to the Keychain.
    private let legacyTokenKey = "auth_token"
    private let legacyUserKey = "user_data"
    private let legacyPurgedKey = "keychain_migration_purged"

    private let modulesKey = "module_access"

    init() {
        purgeLegacyDefaultsIfNeeded()
    }

    func saveToken(_ token: String) {
        keychainSet(Foundation.Data(token.utf8), account: tokenAccount)
    }

    func getToken() -> String? {
        guard let data = keychainGet(account: tokenAccount) else { return nil }
        return String(decoding: data, as: UTF8.self)
    }

    func clearToken() {
        keychainDelete(account: tokenAccount)
    }

    func saveUserData(_ userJson: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: userJson) else { return }
        keychainSet(data, account: userAccount)
    }

    func getUserData() -> [String: Any]? {
        guard let data = keychainGet(account: userAccount) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }

    func saveModules(_ modules: [String]) {
        defaults.set(modules, forKey: modulesKey)
    }

    func getModules() -> [String]? {
        defaults.stringArray(forKey: modulesKey)
    }

    func clearModules() {
        defaults.removeObject(forKey: modulesKey)
    }

    func clearAll() {
        keychainDelete(account: tokenAccount)
        keychainDelete(account: userAccount)
        clearModules()
    }

    // MARK: - Keychain

    private func keychainSet(_ data: Foundation.Data, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var insert = query
            insert[kSecValueData as String] = data
            insert[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            SecItemAdd(insert as CFDictionary, nil)
        }
    }

    private func keychainGet(account: String) -> Foundation.Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess else { return nil }
        return result as? Foundation.Data
    }

    private func keychainDelete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(query as CFDictionary)
    }

    // MARK: - Legacy migration

    private func purgeLegacyDefaultsIfNeeded() {
        guard !defaults.bool(forKey: legacyPurgedKey) else { return }
        defaults.removeObject(forKey: legacyTokenKey)
        defaults.removeObject(forKey: legacyUserKey)
        defaults.set(true, forKey: legacyPurgedKey)
    }
}
