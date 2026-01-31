//
//  WalletViewModel.swift
//  CherryWallet – Non-custodial Solana wallet
//

import Foundation
import SwiftUI
import SolanaSwift

@MainActor
final class WalletViewModel: ObservableObject {
    @Published var wallet: Wallet?
    @Published var balanceSOL: String = "0"
    @Published var balanceLamports: UInt64 = 0
    @Published var transactions: [TransactionItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastRefresh: Date?

    private let keychain = KeychainService.shared
    private let derivation = WalletDerivationService.shared
    private let rpc = SolanaRPCService.shared
    private var pollTask: Task<Void, Never>?

    init() {
        loadWalletFromKeychain()
    }

    func loadWalletFromKeychain() {
        guard let words = try? keychain.loadMnemonic(), !words.isEmpty else {
            wallet = nil
            return
        }
        do {
            let (address, _) = try derivation.deriveKeypair(from: words)
            wallet = Wallet(publicAddress: address)
            refresh()
            startPolling()
        } catch {
            wallet = nil
            errorMessage = "Could not load wallet"
        }
    }

    func refresh() {
        guard let w = wallet else { return }
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let lamports = try await rpc.getBalance(pubkey: w.publicAddress)
                balanceLamports = lamports
                balanceSOL = formatSOL(lamports)
                let sigs = try await rpc.getSignaturesForAddress(pubkey: w.publicAddress, limit: 10)
                var items: [TransactionItem] = []
                for s in sigs {
                    let short = (s.signature ?? "").prefix(8).description + "..."
                    let date = (s.blockTime).map { Date(timeIntervalSince1970: TimeInterval($0)) } ?? Date()
                    let status: TransactionItem.TransactionStatus = s.err != nil ? .failed : .confirmed
                    let amount = await parseSOLAmount(signature: s.signature ?? "", address: w.publicAddress)
                    items.append(TransactionItem(
                        id: s.signature ?? UUID().uuidString,
                        signature: s.signature ?? "",
                        shortSignature: short,
                        amountSOL: amount,
                        date: date,
                        status: status,
                        isSent: amount?.hasPrefix("-") ?? false
                    ))
                }
                transactions = items
                lastRefresh = Date()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    func startPolling() {
        pollTask?.cancel()
        pollTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                guard !Task.isCancelled else { break }
                await MainActor.run { refresh() }
            }
        }
    }

    func stopPolling() {
        pollTask?.cancel()
        pollTask = nil
    }

    private func formatSOL(_ lamports: UInt64) -> String {
        let sol = Double(lamports) / 1_000_000_000.0
        return String(format: "%.4f", sol)
    }

    private func parseSOLAmount(signature: String, address: String) async -> String? {
        guard let tx = try? await rpc.getTransaction(signature: signature),
              let msg = tx.transaction?.message,
              let accountKeys = msg.accountKeys,
              let instructions = msg.instructions else { return nil }
        let myIndex = accountKeys.firstIndex(of: address) ?? -1
        for inst in instructions {
            guard let dataBase64 = inst.data,
                  let data = Data(base64Encoded: dataBase64),
                  data.count >= 12 else { continue }
            let prefix = data.prefix(4)
            if prefix == Data([2, 0, 0, 0]) {
                let lamportsData = data.dropFirst(4).prefix(8)
                guard lamportsData.count == 8 else { continue }
                let lamports = lamportsData.withUnsafeBytes { $0.load(as: UInt64.self).littleEndian }
                let sol = Double(lamports) / 1_000_000_000.0
                let sign = (myIndex >= 0 && inst.accountKeyIndexes?.first == myIndex) ? "-" : "+"
                return "\(sign)\(String(format: "%.4f", sol))"
            }
        }
        return nil
    }
}
