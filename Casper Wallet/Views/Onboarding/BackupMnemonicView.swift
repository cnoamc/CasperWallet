//
//  BackupMnemonicView.swift
//  CherryWallet – Block screenshots; privacy overlay.
//

import SwiftUI

struct BackupMnemonicView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var obscured = true

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Write down your phrase")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Store these 12 words in order. Anyone with this phrase can access your wallet. Never share it.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Text("On iOS, screenshots cannot be fully blocked; keep this screen private.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textTertiary)
                    .padding(.horizontal)
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        if obscured {
                            Button(action: { obscured = false }) {
                                HStack {
                                    Image(systemName: "eye.slash.fill")
                                    Text("Tap to reveal phrase")
                                }
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.accentPurple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(Array(viewModel.generatedMnemonic.enumerated()), id: \.offset) { i, word in
                                    HStack(spacing: 6) {
                                        Text("\(i + 1).")
                                            .foregroundStyle(AppTheme.textTertiary)
                                            .frame(width: 20, alignment: .trailing)
                                        Text(word)
                                            .foregroundStyle(AppTheme.textPrimary)
                                    }
                                    .font(.subheadline)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                Spacer()
                VStack(spacing: 12) {
                    Button(action: { viewModel.saveMnemonicAndProceedToVerify() }) {
                        Text("I've written it down – verify")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.accentPurple)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .disabled(obscured)
                    Button(action: { viewModel.finishBackupWithoutVerify() }) {
                        Text("Skip verification")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}
