//
//  WelcomeView.swift
//  CherryWallet – Phantom-inspired premium dark UI
//

import SwiftUI

struct WelcomeView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 32) {
                Spacer()
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(AppTheme.accentPurple)
                    .shadow(color: AppTheme.accentGlow, radius: 20)
                Text("CherryWallet")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Your keys. Your SOL.\nNon-custodial Solana wallet.")
                    .font(.body)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Spacer()
                VStack(spacing: 16) {
                    Button(action: { viewModel.startCreateWallet() }) {
                        Text("Create Wallet")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.accentPurple)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    Button(action: { viewModel.startImportWallet() }) {
                        Text("Import Wallet")
                            .font(.headline)
                            .foregroundStyle(AppTheme.accentPurple)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}
