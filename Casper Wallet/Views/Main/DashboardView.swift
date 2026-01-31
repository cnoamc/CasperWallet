//
//  DashboardView.swift
//  CherryWallet – Phantom-inspired premium dark UI
//

import SwiftUI

struct DashboardView: View {
    @ObservedObject var walletVM: WalletViewModel
    @State private var showCopyAlert = false
    @State private var showQR = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    Text("Total Balance")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textSecondary)
                    Text(walletVM.balanceUSD)
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                    if walletVM.isLoading {
                        ProgressView()
                            .tint(AppTheme.accentPurple)
                            .padding(.top, 8)
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Assets")
                            .font(.headline)
                            .foregroundStyle(AppTheme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ForEach(Array(walletVM.assets.enumerated()), id: \.offset) { _, asset in
                            GlassCard {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(asset.symbol)
                                            .font(.headline)
                                            .foregroundStyle(AppTheme.textPrimary)
                                        if let price = asset.priceUSD {
                                            Text("$\(String(format: "%.2f", price))")
                                                .font(.caption)
                                                .foregroundStyle(AppTheme.textTertiary)
                                        }
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text(asset.amount)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(AppTheme.textPrimary)
                                        Text(asset.valueUSD)
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Address")
                                .font(.caption)
                                .foregroundStyle(AppTheme.textTertiary)
                            if let w = walletVM.wallet {
                                Text(w.publicAddress)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.textSecondary)
                                    .lineLimit(2)
                                    .truncationMode(.middle)
                                HStack(spacing: 12) {
                                    Button(action: {
                                        UIPasteboard.general.string = w.publicAddress
                                        showCopyAlert = true
                                    }) {
                                        Label("Copy", systemImage: "doc.on.doc")
                                            .font(.subheadline)
                                            .foregroundStyle(AppTheme.accentPurple)
                                    }
                                    Button(action: { showQR = true }) {
                                        Label("QR", systemImage: "qrcode")
                                            .font(.subheadline)
                                            .foregroundStyle(AppTheme.accentPurple)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 24)
                    if let msg = walletVM.errorMessage {
                        Text(msg)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(.horizontal, 24)
                    }
                    Text("Recent transactions")
                        .font(.headline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                    if walletVM.transactions.isEmpty && !walletVM.isLoading {
                        Text("No transactions yet")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.textTertiary)
                            .padding(.vertical, 20)
                    } else {
                        ForEach(walletVM.transactions.prefix(5)) { tx in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(tx.amountSOL ?? "Transaction")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(AppTheme.textPrimary)
                                    Text(tx.shortSignature)
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.textTertiary)
                                }
                                Spacer()
                                Text(tx.date, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                            .padding()
                            .background(AppTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .onTapGesture {
                                if let url = URL(string: "https://solscan.io/tx/\(tx.signature)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                    }
                    Spacer(minLength: 100)
                }
                .padding(.top, 24)
                .refreshable { walletVM.refresh() }
            }
            .alert("Copied", isPresented: $showCopyAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Address copied to clipboard.")
            }
            .sheet(isPresented: $showQR) {
                if let w = walletVM.wallet {
                    ReceiveView(address: w.publicAddress)
                }
            }
        }
        .onAppear { walletVM.refresh() }
    }
}
