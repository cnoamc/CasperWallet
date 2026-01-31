//
//  SendViewModel.swift
//  CherryWallet – Non-custodial Solana wallet
//

import Foundation
import SwiftUI
import SolanaSwift

@MainActor
final class SendViewModel: ObservableObject {
    @Published var recipientAddress: String = ""
    @Published var amountSOL: String = ""
    @Published var estimatedFeeLamports: UInt64 = 5000
    @Published var isEstimatingFee = false
    @Published var sendError: String?
    @Published var lastSentSignature: String?
    @Published var isSending = false

    private let rpc = SolanaRPCService.shared
    private let keychain = KeychainService.shared
    private let derivation = WalletDerivationService.shared

    var reviewAmountSOL: String { amountSOL }
    var reviewRecipient: String { recipientAddress }
    var reviewFeeSOL: String { String(format: "%.6f", Double(estimatedFeeLamports) / 1_000_000_000) }

    func estimateFee() {
        guard !recipientAddress.isEmpty, let amount = Double(amountSOL), amount > 0 else { return }
        isEstimatingFee = true
        Task {
            estimatedFeeLamports = 5000
            isEstimatingFee = false
        }
    }

    func sendSOL(pinVerifier: () async -> Bool) async {
        guard let amount = Double(amountSOL), amount > 0,
              !recipientAddress.trimmingCharacters(in: .whitespaces).isEmpty else {
            sendError = "Invalid amount or recipient"
            return
        }
        let ok = await pinVerifier()
        guard ok else {
            sendError = "Authentication failed"
            return
        }
        isSending = true
        sendError = nil
        lastSentSignature = nil
        defer { isSending = false }

        guard let words = try? keychain.loadMnemonic(), !words.isEmpty else {
            sendError = "Wallet not found"
            return
        }
        do {
            let keyPair = try derivation.loadKeypair(mnemonic: words)
            let lamports = UInt64(amount * 1_000_000_000)
            let endpoint = APIEndPoint(address: "https://api.mainnet-beta.solana.com", network: .mainnetBeta)
            let apiClient = JSONRPCAPIClient(endpoint: endpoint)
            let blockchainClient = BlockchainClient(apiClient: apiClient)
            let toPubkey = try PublicKey(string: recipientAddress.trimmingCharacters(in: .whitespaces))
            let prepared = try await blockchainClient.prepareSendingNativeSOL(
                account: keyPair,
                to: toPubkey,
                amount: lamports
            )
            let signature = try await blockchainClient.sendTransaction(preparedTransaction: prepared)
            lastSentSignature = signature
        } catch {
            sendError = error.localizedDescription
        }
    }
}
