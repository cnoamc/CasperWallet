//
//  OnboardingViewModel.swift
//  CherryWallet – Non-custodial Solana wallet
//

import Foundation
import SwiftUI
import LocalAuthentication

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var flow: OnboardingFlow = .welcome
    @Published var generatedMnemonic: [String] = []
    @Published var importedMnemonicText: String = ""
    @Published var importedWords: [String] { importedMnemonicText.split(separator: " ", omittingEmptySubsequences: true).map(String.init) }
    @Published var pin: String = ""
    @Published var pinConfirm: String = ""
    @Published var errorMessage: String?
    @Published var verificationIndices: [Int] = []
    @Published var verificationOptions: [String] = []
    @Published var selectedVerificationWord: String?
    @Published var verificationStep: Int = 0
    @Published var faceIDAvailable: Bool = false
    @Published var faceIDEnabled: Bool = false

    private let keychain = KeychainService.shared
    private let derivation = WalletDerivationService.shared

    enum OnboardingFlow {
        case welcome
        case createWallet
        case backupMnemonic
        case verifyMnemonic
        case importWallet
        case setPin
        case complete
    }

    init() {
        checkFaceID()
    }

    func checkFaceID() {
        let context = LAContext()
        faceIDAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    }

    func startCreateWallet() {
        errorMessage = nil
        generatedMnemonic = derivation.generateMnemonic(wordCount: 12)
        flow = .backupMnemonic
    }

    func startImportWallet() {
        flow = .importWallet
        errorMessage = nil
    }

    func validateAndImportMnemonic() -> Bool {
        let words = importedWords
        guard words.count == 12 || words.count == 24 else {
            errorMessage = "Enter 12 or 24 words"
            return false
        }
        do {
            _ = try derivation.deriveKeypair(from: words)
            generatedMnemonic = words
            flow = .setPin
            errorMessage = nil
            return true
        } catch {
            errorMessage = "Invalid mnemonic"
            return false
        }
    }

    func saveMnemonicAndProceedToVerify() {
        flow = .verifyMnemonic
        pickVerificationIndices()
    }

    private func pickVerificationIndices() {
        let count = min(3, generatedMnemonic.count)
        verificationIndices = (0..<generatedMnemonic.count).shuffled().prefix(count).sorted()
        verificationStep = 0
        setVerificationOptions()
    }

    private func setVerificationOptions() {
        let idx = verificationIndices[verificationStep]
        let correct = generatedMnemonic[idx]
        var opts = [correct]
        let others = BIP39Wordlist.english.filter { !generatedMnemonic.contains($0) }.shuffled().prefix(3)
        opts.append(contentsOf: others)
        verificationOptions = opts.shuffled()
        selectedVerificationWord = nil
    }

    func selectVerificationWord(_ word: String) {
        selectedVerificationWord = word
    }

    func confirmVerificationStep() -> Bool {
        guard let selected = selectedVerificationWord else { return false }
        let idx = verificationIndices[verificationStep]
        guard selected == generatedMnemonic[idx] else {
            errorMessage = "Wrong word. Try again."
            return false
        }
        errorMessage = nil
        if verificationStep + 1 >= verificationIndices.count {
            flow = .setPin
            return true
        }
        verificationStep += 1
        setVerificationOptions()
        return true
    }

    func finishBackupWithoutVerify() {
        flow = .setPin
    }

    func setPINAndComplete() -> Bool {
        guard pin.count >= 4, pin == pinConfirm else {
            errorMessage = "PIN must match and be at least 4 digits"
            return false
        }
        do {
            try keychain.saveMnemonic(generatedMnemonic)
            try keychain.savePIN(pin)
            keychain.isFaceIDEnabled = faceIDEnabled
            keychain.hasCompletedOnboarding = true
            flow = .complete
            errorMessage = nil
            return true
        } catch {
            errorMessage = "Could not save"
            return false
        }
    }

    func skipToSetPin() {
        flow = .setPin
    }
}

/// BIP39 English wordlist for verification wrong-option choices (subset; full list in BIP39 package).
private enum BIP39Wordlist {
    static let english: [String] = [
        "abandon", "ability", "able", "about", "above", "absent", "absorb", "abstract", "absurd", "abuse",
        "access", "accident", "account", "accuse", "achieve", "acid", "acoustic", "acquire", "across", "act",
        "action", "actor", "actress", "actual", "adapt", "add", "addict", "address", "adjust", "admit",
        "adult", "advance", "advice", "aerobic", "affair", "afford", "afraid", "again", "age", "agent"
    ]
}
