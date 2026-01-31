//
//  ImportWalletView.swift
//  CherryWallet
//

import SwiftUI

struct ImportWalletView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    Text("Import wallet")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text("Enter your 12- or 24-word recovery phrase. Never share it.")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    if let msg = viewModel.errorMessage {
                        Text(msg)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    GlassCard {
                        TextEditor(text: $viewModel.importedMnemonicText)
                            .focused($focused)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .foregroundStyle(AppTheme.textPrimary)
                            .frame(minHeight: 120)
                            .onTapGesture { focused = true }
                    }
                    .padding(.horizontal, 24)
                    Button(action: { _ = viewModel.validateAndImportMnemonic() }) {
                        Text("Import")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.accentPurple)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
                }
            }
        }
    }
}
