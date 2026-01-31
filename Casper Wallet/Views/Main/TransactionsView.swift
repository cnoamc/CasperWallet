//
//  TransactionsView.swift
//  CherryWallet – List tx: signature, amount, date, status
//

import SwiftUI

struct TransactionsView: View {
    @ObservedObject var walletVM: WalletViewModel

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(walletVM.transactions) { tx in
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
                            VStack(alignment: .trailing, spacing: 4) {
                                Text(tx.date, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.textSecondary)
                                Text(tx.status.rawValue)
                                    .font(.caption2)
                                    .foregroundStyle(statusColor(tx.status))
                            }
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .onTapGesture {
                            if let url = URL(string: "https://solscan.io/tx/\(tx.signature)") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.top, 24)
                .refreshable { walletVM.refresh() }
            }
            .navigationTitle("Transactions")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { walletVM.refresh() }
    }

    private func statusColor(_ s: TransactionItem.TransactionStatus) -> Color {
        switch s {
        case .finalized, .confirmed, .processed: return AppTheme.accentPurple
        case .failed: return .red
        case .unknown: return AppTheme.textTertiary
        }
    }
}
