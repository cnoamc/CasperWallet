//
//  PriceService.swift
//  CherryWallet – Fiat prices (CoinGecko)
//

import Foundation

/// Fetches crypto prices in USD from CoinGecko (no API key required for simple price).
final class PriceService: Sendable {
    static let shared = PriceService()
    private let session: URLSession
    private let baseURL = "https://api.coingecko.com/api/v3"

    private init(session: URLSession = .shared) {
        self.session = session
    }

    /// SOL price in USD.
    func getSOLPriceUSD() async throws -> Double {
        let url = URL(string: "\(baseURL)/simple/price?ids=solana&vs_currencies=usd")!
        let (data, _) = try await session.data(from: url)
        struct Response: Decodable {
            let solana: Solana?
            struct Solana: Decodable {
                let usd: Double
            }
        }
        let decoded = try JSONDecoder().decode([String: [String: Double]].self, from: data)
        guard let usd = decoded["solana"]?["usd"] else {
            throw PriceError.missingPrice
        }
        return usd
    }

    /// Multiple coins: id -> USD price. e.g. ["solana": 150.0]
    func getPricesUSD(ids: [String]) async throws -> [String: Double] {
        let list = ids.joined(separator: ",")
        let url = URL(string: "\(baseURL)/simple/price?ids=\(list)&vs_currencies=usd")!
        let (data, _) = try await session.data(from: url)
        let decoded = try JSONDecoder().decode([String: [String: Double]].self, from: data)
        var result: [String: Double] = [:]
        for (id, cur) in decoded {
            if let usd = cur["usd"] {
                result[id] = usd
            }
        }
        return result
    }
}

enum PriceError: Error {
    case missingPrice
}
