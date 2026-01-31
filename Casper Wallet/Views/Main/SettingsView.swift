//
//  SettingsView.swift
//  CherryWallet
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var walletVM: WalletViewModel
    @State private var showLogoutAlert = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            List {
                Section {
                    Toggle("Face ID", isOn: Binding(
                        get: { KeychainService.shared.isFaceIDEnabled },
                        set: { KeychainService.shared.isFaceIDEnabled = $0 }
                    ))
                    .tint(AppTheme.accentPurple)
                    .foregroundStyle(AppTheme.textPrimary)
                } header: {
                    Text("Security")
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .listRowBackground(AppTheme.cardBackground)
                .listRowSeparatorTint(AppTheme.separator)
                Section {
                    Button("Log out (remove wallet from this device)", role: .destructive) {
                        showLogoutAlert = true
                    }
                    .foregroundStyle(.red)
                }
                .listRowBackground(AppTheme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .alert("Log out?", isPresented: $showLogoutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Log out", role: .destructive) {
                    try? KeychainService.shared.deleteMnemonic()
                    try? KeychainService.shared.deletePIN()
                    KeychainService.shared.hasCompletedOnboarding = false
                    walletVM.loadWalletFromKeychain()
                    walletVM.stopPolling()
                    NotificationCenter.default.post(name: .userDidLogout, object: nil)
                }
            } message: {
                Text("You will need your recovery phrase to import the wallet again. Make sure it is backed up.")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
