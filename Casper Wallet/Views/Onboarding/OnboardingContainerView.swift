//
//  OnboardingContainerView.swift
//  CherryWallet – Routes onboarding flow
//

import SwiftUI

struct OnboardingContainerView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    var onComplete: (() -> Void)?

    var body: some View {
        Group {
            switch viewModel.flow {
            case .welcome:
                WelcomeView(viewModel: viewModel)
            case .signInUp:
                SignInUpView(viewModel: viewModel)
            case .createWallet:
                CreateWalletView(viewModel: viewModel)
            case .backupMnemonic:
                BackupMnemonicView(viewModel: viewModel)
            case .verifyMnemonic:
                VerifyMnemonicView(viewModel: viewModel)
            case .importWallet:
                ImportWalletView(viewModel: viewModel)
            case .setPin:
                SetPinView(viewModel: viewModel)
            case .complete:
                Color.clear
                    .onAppear { onComplete?() }
            }
        }
    }
}
