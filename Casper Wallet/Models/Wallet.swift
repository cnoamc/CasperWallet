//
//  Wallet.swift
//  CherryWallet – Non-custodial Solana wallet
//

import Foundation

/// Represents the user's Solana wallet (public address; keypair held in secure storage).
struct Wallet: Sendable {
    let publicAddress: String

    init(publicAddress: String) {
        self.publicAddress = publicAddress
    }
}
