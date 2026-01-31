//
//  SignInUpView.swift
//  CherryWallet – Sign in / Sign up options: phrase, Apple, Google
//

import SwiftUI
import AuthenticationServices

struct SignInUpView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                HStack {
                    Button(action: { viewModel.goBackToWelcome() }) {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .padding(.leading, 8)
                    Spacer()
                }
                Text("Sign in or create wallet")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Choose how you want to get started.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Spacer()
                VStack(spacing: 12) {
                    SignInWithAppleButton(
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            viewModel.handleSignInWithApple(result: result)
                        }
                    )
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .frame(height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Button(action: { viewModel.handleSignInWithGoogle() }) {
                        HStack(spacing: 12) {
                            Image(systemName: "globe")
                                .font(.title3)
                            Text("Continue with Google")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)

                    HStack {
                        Rectangle().fill(AppTheme.separator).frame(height: 1)
                        Text("or use recovery phrase")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textTertiary)
                        Rectangle().fill(AppTheme.separator).frame(height: 1)
                    }
                    .padding(.vertical, 8)

                    Button(action: { viewModel.startCreateWallet() }) {
                        Text("Create Wallet")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(AppTheme.accentPurple)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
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
                if let msg = viewModel.errorMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(.top, 8)
                }
                Spacer()
            }
            .padding(.top, 40)
        }
    }
}
