//
//  SetPinView.swift
//  CherryWallet – PIN + optional Face ID
//

import SwiftUI
import LocalAuthentication

struct SetPinView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var pinDigits: String = ""
    @State private var confirmDigits: String = ""
    @State private var step: Int = 1
    @FocusState private var pinFocused: Bool

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                Text(step == 1 ? "Set PIN" : "Confirm PIN")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Use at least 4 digits. You'll need this to unlock the app.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                if step == 2 {
                    Toggle("Use Face ID when available", isOn: $viewModel.faceIDEnabled)
                        .tint(AppTheme.accentPurple)
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(.horizontal, 24)
                        .disabled(!viewModel.faceIDAvailable)
                }
                SecureField("PIN", text: step == 1 ? $pinDigits : $confirmDigits)
                    .focused($pinFocused)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                    .onChange(of: step == 1 ? pinDigits : confirmDigits) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        if step == 1 {
                            pinDigits = String(filtered.prefix(6))
                            if pinDigits.count >= 4 { viewModel.pin = pinDigits }
                        } else {
                            confirmDigits = String(filtered.prefix(6))
                            if confirmDigits.count >= 4 { viewModel.pinConfirm = confirmDigits }
                        }
                    }
                if let msg = viewModel.errorMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
                Spacer()
                Button(action: {
                    if step == 1 {
                        viewModel.pin = pinDigits
                        step = 2
                        confirmDigits = ""
                        viewModel.pinConfirm = ""
                    } else {
                        viewModel.pinConfirm = confirmDigits
                        _ = viewModel.setPINAndComplete()
                    }
                }) {
                    Text(step == 1 ? "Next" : "Create wallet")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppTheme.accentPurple)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .disabled(step == 1 ? pinDigits.count < 4 : confirmDigits.count < 4)
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
        .onAppear { pinFocused = true }
    }
}
