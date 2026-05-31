---
title: Pitch — for colleagues
description: NosoX — Pitch — for colleagues
---


> Privacy money, formalized. Mineable on a Raspberry Pi, inherits the
> entire 2018–2024 Noso ledger, no team allocation.


## The pitch in three bullets

- **Privacy by default.** Every native v2 transaction is a Mimblewimble
  transaction. No optional shielding, no "secret tab". Amounts and
  addresses never appear on chain.
- **Mining democracy.** A Raspberry Pi 4 produces a block once a day
  at network launch. No proprietary ASICs, no GPU arms race. Argon2id
  memory-hardness levels the field.
- **Trust-minimal inheritance.** Every non-zero v1 account ships in
  the NosoX genesis block. Original keys still spend. Lost the key?
  Sorry — no centralised claim service can fix that. Honest design.


## v1 → v2 — what changed

| Aspect | v1 (Pascal, 2018–2024) | v2 (Go, 2026+) |
| --- | --- | --- |
| Language | Pascal (Lazarus IDE) | Go 1.23+ |
| Addresses | SHA-256→RIPEMD-160 over Base64 pubkey + B58 sum-of-indices | None on chain (MW) |
| Signatures | secp256k1 + SHA-1 + ECDSA (DER → Base64) | Ed25519 (wallet) + Schnorr (kernel) |
| Consensus hash | MD5 over prefix-5 of secondary hashes | SHA-256 over full header |
| Privacy | Amounts public, addresses public | Amounts hidden, addresses absent |
| Range proofs | None | Borromean ZK, constant-time prover |
| Storage | Packed Pascal records, in-place overwrites | BadgerDB, atomic writes |
| P2P | Raw TCP, line-based, `MaxLineLength=MaxInt` | libp2p + gossipsub + Noise + NAT |
| Network identity | Bare IP | libp2p peer-ID from Ed25519 host key |
| Reorg | Implicit, no cap | `ReorgTo` + checkpoint guard + 5 400-block hard ceiling |
| Wallet at rest | Plain binary | Argon2id + XChaCha20-Poly1305, mlock'd |
| RPC auth | "RPCPass" present, never enforced | Bearer token + constant-time compare |
| Seed discovery | Hardcoded list only | Hardcoded + DNS TXT + CLI override |
| Block time | 600 s | 120 s |
| Max supply | ~21 M NOSO | ~24 M NOSO (preserves emission curve) |
| Tests | None visible | 99 functions + 5 fuzz harnesses |
| Audit | None | AUDIT.md + 4–6 week external pass planned |


## Architecture, briefly

```
┌──────────────────────┐
│   nosox-cli wallet   │  Slatepack pay/receive/finalize
└──────────┬───────────┘
           │ JSON-RPC (Bearer auth)
┌──────────▼───────────┐
│       nosoxd         │  daemon
│  ┌──────────────┐    │
│  │  Chain       │  ◄─┼─── BadgerDB store
│  │  Mempool     │  ◄─┼─── fee-desc sort, dedup
│  │  Miner       │  ◄─┼─── Argon2id 64 MiB, multi-thread
│  │  RPC         │    │
│  └──────────────┘    │
│         ▲            │
│         │ libp2p     │
│         ▼            │
│  ┌──────────────┐    │
│  │  gossipsub   │    │  /nosox/<magic>/blocks, /txs
│  │  /hello/1    │    │  status exchange
│  │  /sync/1     │    │  block-range fetch
│  └──────────────┘    │
└──────────┬───────────┘
           │ TCP + Noise
           ▼
        Other peers
```

A reader-only **nosox-explorer** runs as a separate binary that
consumes the JSON-RPC; it never has access to mutating endpoints
unless the operator chooses to share the Bearer token.


## What it does NOT promise

- It does NOT promise to recover lost v1 keys. Trustless airdrop has
  no central authority.
- It does NOT promise mainnet-grade safety today. The external audit
  is a real prerequisite, not a nice-to-have.
- It does NOT promise economic upside. There is no marketing team,
  no listing campaign, no influencer outreach budget. The token
  economics are a fair-launch baseline; whatever price discovery
  happens, happens.


## Contact / next step

Source: https://github.com/Noso-Project/noso-go

For technical questions and audit scoping, open an issue. For
operational coordination (running a seed node, hosting a relay, becoming
a checkpoint validator), reach the maintainer via the contact channel
listed on the GitHub README.
