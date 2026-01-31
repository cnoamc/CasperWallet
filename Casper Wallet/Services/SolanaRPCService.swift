//
//  SolanaRPCService.swift
//  CherryWallet – Non-custodial Solana wallet
//  Solana JSON-RPC via URLSession (Mainnet). No custody; read/send only.
//

import Foundation

/// Solana JSON-RPC over URLSession. Mainnet only. Never logs secrets.
final class SolanaRPCService: Sendable {
    static let shared = SolanaRPCService()
    private let baseURL = "https://api.mainnet-beta.solana.com"
    private let session: URLSession = {
        let c = URLSessionConfiguration.default
        c.timeoutIntervalForRequest = 30
        return URLSession(configuration: c)
    }()

    private init() {}

    // MARK: - RPC helpers

    private func request<T: Decodable>(method: String, params: [Any]) async throws -> T {
        let body: [String: Any] = [
            "jsonrpc": "2.0",
            "id": 1,
            "method": method,
            "params": params
        ]
        var req = URLRequest(url: URL(string: baseURL)!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await session.data(for: req)
        let decoded = try JSONDecoder().decode(RPCResponse<T>.self, from: data)
        if let error = decoded.error {
            throw SolanaRPCError.rpcError(error.message)
        }
        guard let result = decoded.result else {
            throw SolanaRPCError.missingResult
        }
        return result
    }

    // MARK: - Public API

    /// getBalance – returns value in lamports.
    func getBalance(pubkey: String) async throws -> UInt64 {
        struct BalanceResult: Decodable {
            let value: UInt64?
        }
        let r: BalanceResult = try await request(method: "getBalance", params: [pubkey])
        return r.value ?? 0
    }

    /// getSignaturesForAddress – last N signatures.
    func getSignaturesForAddress(pubkey: String, limit: Int = 10) async throws -> [SignatureInfo] {
        struct SigResult: Decodable {
            let result: [SignatureInfo]?
        }
        let r: SigResult = try await request(method: "getSignaturesForAddress", params: [pubkey, ["limit": limit]])
        return r.result ?? []
    }

    /// getTransaction – full transaction by signature.
    func getTransaction(signature: String) async throws -> TransactionDetails? {
        struct TxResult: Decodable {
            let result: TransactionDetails?
        }
        let r: TxResult = try await request(method: "getTransaction", params: [signature, ["encoding": "json", "maxSupportedTransactionVersion": 0]])
        return r.result
    }

    /// sendTransaction – broadcast base64-encoded signed transaction.
    func sendTransaction(base64SignedTx: String) async throws -> String {
        struct TxIdResult: Decodable {
            let result: String?
        }
        let r: TxIdResult = try await request(method: "sendTransaction", params: [base64SignedTx])
        guard let sig = r.result else { throw SolanaRPCError.missingResult }
        return sig
    }

    /// getLatestBlockhash – returns blockhash and lastValidBlockHeight.
    func getLatestBlockhash() async throws -> (blockhash: String, lastValidBlockHeight: UInt64) {
        struct BlockhashResult: Decodable {
            let value: Value?
            struct Value: Decodable {
                let blockhash: String?
                let lastValidBlockHeight: UInt64?
            }
        }
        let r: BlockhashResult = try await request(method: "getLatestBlockhash", params: [["commitment": "finalized"]])
        guard let v = r.value, let bh = v.blockhash, let h = v.lastValidBlockHeight else {
            throw SolanaRPCError.missingResult
        }
        return (bh, h)
    }

    /// getFeeForMessage – estimate fee for a base64-encoded message (optional).
    func getFeeForMessage(base64Message: String) async throws -> UInt64? {
        struct FeeResult: Decodable {
            let value: UInt64?
        }
        let r: FeeResult = try await request(method: "getFeeForMessage", params: [base64Message])
        return r.value
    }
}

// MARK: - DTOs

private struct RPCResponse<T: Decodable>: Decodable {
    let result: T?
    let error: RPCError?
    struct RPCError: Decodable {
        let message: String
    }
}

struct SignatureInfo: Decodable, Sendable {
    let signature: String?
    let blockTime: Int64?
    let err: AnyCodable?
}

struct TransactionDetails: Decodable, Sendable {
    let slot: UInt64?
    let meta: TransactionMeta?
    let transaction: TransactionPayload?
}

struct TransactionMeta: Decodable, Sendable {
    let err: AnyCodable?
}

struct TransactionPayload: Decodable, Sendable {
    let message: MessagePayload?
}

struct MessagePayload: Decodable, Sendable {
    let accountKeys: [String]?
    let instructions: [InstructionPayload]?
}

struct InstructionPayload: Decodable, Sendable {
    let programIdIndex: Int?
    let accountKeyIndexes: [Int]?
    let data: String?
}

/// Consumes any JSON value (used for optional `err` field).
struct AnyCodable: Decodable, Sendable {
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { return }
        if (try? c.decode(Bool.self)) != nil { return }
        if (try? c.decode(Int.self)) != nil { return }
        if (try? c.decode(Double.self)) != nil { return }
        if (try? c.decode(String.self)) != nil { return }
        if (try? c.decode([AnyCodable].self)) != nil { return }
        if (try? c.decode([String: AnyCodable].self)) != nil { return }
    }
}

enum SolanaRPCError: Error, LocalizedError {
    case rpcError(String)
    case missingResult
    var errorDescription: String? {
        switch self {
        case .rpcError(let msg): return msg
        case .missingResult: return "Missing RPC result"
        }
    }
}
