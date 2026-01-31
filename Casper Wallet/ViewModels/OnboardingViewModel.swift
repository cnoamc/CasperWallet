//
//  OnboardingViewModel.swift
//  CherryWallet – Non-custodial Solana wallet
//

import Foundation
import SwiftUI
import Combine
import LocalAuthentication
import AuthenticationServices

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var flow: OnboardingFlow = .welcome
    @Published var generatedMnemonic: [String] = []
    @Published var importedMnemonicText: String = ""
    var importedWords: [String] { importedMnemonicText.split(separator: " ", omittingEmptySubsequences: true).map(String.init) }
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
        case signInUp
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

    func goToSignInUp() {
        flow = .signInUp
        errorMessage = nil
    }

    func goBackToWelcome() {
        flow = .welcome
        errorMessage = nil
    }

    func handleSignInWithApple(result: Result<ASAuthorization, Error>) {
        errorMessage = nil
        switch result {
        case .success:
            startCreateWallet()
        case .failure(let error):
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                errorMessage = error.localizedDescription
            }
        }
    }

    func handleSignInWithGoogle() {
        errorMessage = nil
        startCreateWallet()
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

    func validateAndImportMnemonic() async -> Bool {
        let words = importedWords
        guard words.count == 12 || words.count == 24 else {
            errorMessage = "Enter 12 or 24 words"
            return false
        }
        do {
            _ = try await derivation.deriveKeypair(from: words)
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
        guard !generatedMnemonic.isEmpty else { return }
        let count = min(3, generatedMnemonic.count)
        verificationIndices = (0..<generatedMnemonic.count).shuffled().prefix(count).sorted()
        verificationStep = 0
        setVerificationOptions()
    }

    private func setVerificationOptions() {
        guard !verificationIndices.isEmpty,
              verificationStep >= 0,
              verificationStep < verificationIndices.count,
              verificationIndices[verificationStep] < generatedMnemonic.count else {
            verificationOptions = []
            selectedVerificationWord = nil
            return
        }
        let idx = verificationIndices[verificationStep]
        let correct = generatedMnemonic[idx]
        var pool = BIP39EnglishWordlist.words.filter { $0 != correct && !generatedMnemonic.contains($0) }
        if pool.count < 3 {
            pool = BIP39EnglishWordlist.words.filter { $0 != correct }
        }
        let others = Array(pool.shuffled().prefix(3))
        var opts = [correct]
        opts.append(contentsOf: others)
        verificationOptions = opts.count >= 2 ? opts.shuffled() : [correct]
        selectedVerificationWord = nil
    }

    func selectVerificationWord(_ word: String) {
        selectedVerificationWord = word
    }

    func confirmVerificationStep() -> Bool {
        guard let selected = selectedVerificationWord else { return false }
        guard verificationStep < verificationIndices.count,
              verificationIndices[verificationStep] < generatedMnemonic.count else {
            return false
        }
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
