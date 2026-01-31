//
//  TransactionItem.swift
//  CherryWallet – Non-custodial Solana wallet
//

import Foundation

/// Display model for a transaction in the list.
struct TransactionItem: Identifiable, Sendable {
    let id: String
    let signature: String
    let shortSignature: String
    let amountSOL: String?
    let date: Date
    let status: TransactionStatus
    let isSent: Bool

    enum TransactionStatus: String, Sendable {
        case processed
        case confirmed
        case finalized
        case failed
        case unknown
    }
}
