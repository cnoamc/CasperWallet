//
//  SendView.swift
//  CherryWallet – Send SOL flow
//

import SwiftUI

struct SendView: View {
    @ObservedObject var sendVM: SendViewModel
    @ObservedObject var walletVM: WalletViewModel
    @State private var showReview = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    Text("Send SOL")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recipient")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textTertiary)
                            TextField("Address", text: $sendVM.recipientAddress)
                                .textFieldStyle(.plain)
                                .foregroundStyle(AppTheme.textPrimary)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 24)
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Amount (SOL)")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textTertiary)
                            TextField("0", text: $sendVM.amountSOL)
                                .textFieldStyle(.plain)
                                .foregroundStyle(AppTheme.textPrimary)
                                .keyboardType(.decimalPad)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 24)
                    Text("Network fee ≈ \(sendVM.reviewFeeSOL) SOL")
                        .font(.caption)
                        .foregroundStyle(AppTheme.textTertiary)
                    if let msg = sendVM.sendError {
                        Text(msg)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(.horizontal, 24)
                    }
                    Button(action: { showReview = true }) {
                        Text("Review")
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
                    Spacer(minLength: 100)
                }
                .padding(.top, 24)
            }
            .sheet(isPresented: $showReview) {
                NavigationStack {
                    SendReviewView(sendVM: sendVM, walletVM: walletVM)
                        .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showReview = false } } }
                }
            }
        }
    }
}
