//
//  KeychainService.swift
//  CherryWallet – Non-custodial Solana wallet
//  Stores mnemonic and PIN only on-device. Never log secrets.
//

import Foundation
import Security

final class KeychainService: Sendable {
    static let shared = KeychainService()

    private let mnemonicKey = "com.cherrywallet.mnemonic"
    private let pinKey = "com.cherrywallet.pin"
    private let hasCompletedOnboardingKey = "com.cherrywallet.hasCompletedOnboarding"
    private let faceIDEnabledKey = "com.cherrywallet.faceIDEnabled"

    private init() {}

    // MARK: - Mnemonic (never log)

    func saveMnemonic(_ words: [String]) throws {
        let data = try JSONEncoder().encode(words)
        try save(data, key: mnemonicKey, access: .whenUnlockedThisDeviceOnly)
    }

    func loadMnemonic() throws -> [String]? {
        guard let data = try load(key: mnemonicKey) else { return nil }
        return try JSONDecoder().decode([String].self, from: data)
    }

    func deleteMnemonic() throws {
        try delete(key: mnemonicKey)
    }

    // MARK: - PIN

    func savePIN(_ pin: String) throws {
        guard let data = pin.data(using: .utf8) else { return }
        try save(data, key: pinKey, access: .whenUnlockedThisDeviceOnly)
    }

    func verifyPIN(_ pin: String) -> Bool {
        guard let data = try? load(key: pinKey),
              let stored = String(data: data, encoding: .utf8) else { return false }
        return stored == pin
    }

    func deletePIN() throws {
        try delete(key: pinKey)
    }

    // MARK: - Settings (UserDefaults for non-sensitive)

    var hasCompletedOnboarding: Bool {
        get { UserDefaults.standard.bool(forKey: hasCompletedOnboardingKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasCompletedOnboardingKey) }
    }

    var isFaceIDEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: faceIDEnabledKey) }
        set { UserDefaults.standard.set(newValue, forKey: faceIDEnabledKey) }
    }

    // MARK: - Keychain helpers

    private func save(_ data: Data, key: String, access: CFString) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: access
        ]
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        if status != errSecSuccess {
            throw KeychainError.saveFailed(status)
        }
    }

    private func load(key: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        if status != errSecSuccess { throw KeychainError.loadFailed(status) }
        return result as? Data
    }

    private func delete(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        let status = SecItemDelete(query as CFDictionary)
        if status != errSecSuccess && status != errSecItemNotFound {
            throw KeychainError.deleteFailed(status)
        }
    }
}

enum KeychainError: Error, LocalizedError {
    case saveFailed(OSStatus)
    case loadFailed(OSStatus)
    case deleteFailed(OSStatus)
    var errorDescription: String? { "Keychain error" }
}
