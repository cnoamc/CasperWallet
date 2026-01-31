//
//  WalletDerivationService.swift
//  CherryWallet – Non-custodial Solana wallet
//  BIP39 mnemonic → Solana keypair. Uses BIP39 for generation, SolanaSwift for derivation.
//

import Foundation
import SolanaSwift
import BIP39

/// Derives Solana keypair from mnemonic. Never logs phrases or private keys.
final class WalletDerivationService: Sendable {
    static let shared = WalletDerivationService()
    private static let derivablePath = DerivablePath(type: .bip44Change, walletIndex: 0, accountIndex: 0)

    private init() {}

    /// Generate a new BIP39 mnemonic (12 or 24 words). Caller must persist securely.
    func generateMnemonic(wordCount: Int = 12) -> [String] {
        let security: EntropySecurity = wordCount == 24 ? .strongest : .weakest
        let entropy = EntropyGenerator().entropy(security: security)
        let wordList = EnglishWordListProvider().wordList
        let mnemonicString = MnemonicConstructor().mnemonic(entropy: entropy, wordList: wordList)
        return mnemonicString.split(separator: " ").map(String.init)
    }

    /// Validate mnemonic and derive keypair. Returns public address.
    func deriveKeypair(from words: [String]) throws -> (publicKey: String, keyPair: KeyPair) {
        let keyPair = try KeyPair(phrases: words, network: .mainnetBeta, derivablePath: Self.derivablePath)
        let address = keyPair.publicKey.base58EncodedString
        return (address, keyPair)
    }

    /// Load keypair from stored mnemonic (from Keychain). Do not log.
    func loadKeypair(mnemonic: [String]) throws -> KeyPair {
        try KeyPair(phrases: mnemonic, network: .mainnetBeta, derivablePath: Self.derivablePath)
    }
}
