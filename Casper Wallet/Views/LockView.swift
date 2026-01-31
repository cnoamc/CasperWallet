//
//  LockView.swift
//  CherryWallet – PIN / Face ID unlock
//

import SwiftUI
import LocalAuthentication

struct LockView: View {
    let onUnlocked: () -> Void
    @State private var pin = ""
    @State private var errorMessage: String?
    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Unlock CherryWallet")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                SecureField("PIN", text: $pin)
                    .focused($focused)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                    .onChange(of: pin) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        pin = String(filtered.prefix(6))
                        if pin.count >= 4 && KeychainService.shared.verifyPIN(pin) {
                            onUnlocked()
                        }
                    }
                if KeychainService.shared.isFaceIDEnabled {
                    Button("Use Face ID") {
                        let context = LAContext()
                        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock CherryWallet") { ok, _ in
                            DispatchQueue.main.async {
                                if ok { onUnlocked() }
                                else { errorMessage = "Face ID failed" }
                            }
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.accentPurple)
                }
                if let msg = errorMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .onAppear {
            if KeychainService.shared.isFaceIDEnabled {
                let context = LAContext()
                context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock CherryWallet") { ok, _ in
                    DispatchQueue.main.async {
                        if ok { onUnlocked() }
                    }
                }
            } else {
                focused = true
            }
        }
    }
}
