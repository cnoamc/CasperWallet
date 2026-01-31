//
//  SendReviewView.swift
//  CherryWallet – Review + PIN/Face ID confirm + broadcast
//

import SwiftUI
import LocalAuthentication

struct SendReviewView: View {
    @ObservedObject var sendVM: SendViewModel
    @ObservedObject var walletVM: WalletViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showPinSheet = false
    @State private var pinInput = ""
    @State private var sendDone = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Review send")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                GlassCard {
                    VStack(alignment: .leading, spacing: 16) {
                        row("To", sendVM.reviewRecipient)
                        Divider().background(AppTheme.separator)
                        row("Amount", "\(sendVM.reviewAmountSOL) SOL")
                        row("Network fee", "\(sendVM.reviewFeeSOL) SOL")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 24)
                if sendVM.isSending {
                    ProgressView()
                        .tint(AppTheme.accentPurple)
                } else if let sig = sendVM.lastSentSignature {
                    VStack(spacing: 12) {
                        Text("Sent")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textPrimary)
                        if let url = URL(string: "https://solscan.io/tx/\(sig)") {
                            Link("View on Explorer", destination: url)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.accentPurple)
                        }
                        Button("Done") {
                            sendDone = true
                            walletVM.refresh()
                            dismiss()
                        }
                        .font(.headline)
                        .foregroundStyle(AppTheme.accentPurple)
                    }
                    .padding(.top, 20)
                } else {
                    Button(action: { showPinSheet = true }) {
                        Text("Confirm & send")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.accentPurple)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }
                Spacer()
            }
            .padding(.top, 24)
            .sheet(isPresented: $showPinSheet) {
                PinConfirmSheet(
                    pinInput: $pinInput,
                    onConfirm: { verifier in
                        showPinSheet = false
                        Task {
                            await sendVM.sendSOL(pinVerifier: verifier)
                        }
                    },
                    onCancel: { showPinSheet = false }
                )
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textTertiary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }
}

struct PinConfirmSheet: View {
    @Binding var pinInput: String
    let onConfirm: (@escaping () async -> Bool) -> Void
    let onCancel: () -> Void
    @State private var useFaceID = true

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Confirm with PIN")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                SecureField("PIN", text: $pinInput)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                if useFaceID {
                    Button("Use Face ID") {
                        let context = LAContext()
                        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock to send") { ok, _ in
                            DispatchQueue.main.async {
                                if ok {
                                    onConfirm { true }
                                }
                            }
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.accentPurple)
                }
                HStack(spacing: 20) {
                    Button("Cancel", action: onCancel)
                        .foregroundStyle(AppTheme.textSecondary)
                    Button("Confirm") {
                        let pin = pinInput
                        onConfirm { KeychainService.shared.verifyPIN(pin) }
                    }
                    .foregroundStyle(AppTheme.accentPurple)
                    .disabled(pinInput.isEmpty)
                }
                .padding(.top, 16)
            }
        }
    }
}
