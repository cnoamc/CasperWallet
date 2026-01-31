//
//  VerifyMnemonicView.swift
//  CherryWallet
//

import SwiftUI

struct VerifyMnemonicView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Verify your phrase")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                let idx = viewModel.verificationIndices[safe: viewModel.verificationStep] ?? 0
                Text("Select word #\(idx + 1)")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                if let msg = viewModel.errorMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                GlassCard {
                    VStack(spacing: 12) {
                        ForEach(viewModel.verificationOptions, id: \.self) { word in
                            Button(action: { viewModel.selectVerificationWord(word) }) {
                                Text(word)
                                    .font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(viewModel.selectedVerificationWord == word ? AppTheme.accentPurple.opacity(0.3) : Color.clear)
                                    .foregroundStyle(AppTheme.textPrimary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 24)
                Spacer()
                Button(action: { _ = viewModel.confirmVerificationStep() }) {
                    Text("Confirm")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppTheme.accentPurple)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .disabled(viewModel.selectedVerificationWord == nil)
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
