# CherryWallet – Non-Custodial Solana Wallet (iOS)

## SPM Dependencies (required)

The project references these Swift packages. If Xcode did not resolve them automatically:

1. **File → Add Package Dependencies…** (or **File → Packages → Resolve Package Versions**).
2. Add / resolve:

### 1. SolanaSwift (KeyPair from mnemonic, transaction building, RPC)

- **URL:** `https://github.com/p2p-org/solana-swift`
- **Version:** `5.0.0` or later (Up to Next Major).
- **Product:** `SolanaSwift` (link to app target).

Used for: restoring KeyPair from mnemonic, building/signing SOL transfers via `BlockchainClient`. The app also implements a custom `SolanaRPCService` with `URLSession` for JSON-RPC (getBalance, getSignaturesForAddress, getTransaction, sendTransaction, getLatestBlockhash).

### 2. BIP39 (mnemonic generation)

- **URL:** `https://github.com/anquii/BIP39`
- **Version:** `1.0.0` or later (Up to Next Major).
- **Product:** `BIP39` (link to app target).

Used for: generating new 12/24-word mnemonics. Import validation and keypair derivation use SolanaSwift’s `KeyPair(phrases:network:derivablePath:)`.

---

After resolving packages, build the project (⌘B). No CocoaPods or other package managers are required.

**If `BlockchainClient.prepareSendingNativeSOL` fails:** some versions use `from:` instead of `account:`; in `SendViewModel.swift` change `account: keyPair` to `from: keyPair`.
