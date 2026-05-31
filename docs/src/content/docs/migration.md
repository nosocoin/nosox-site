---
title: Migration from v1
description: "NosoX — Migration from v1"
---


## Short version

Every non-zero balance in the v1 `sumary.psk` automatically appears in
the NosoX genesis as a **Legacy UTXO**. Your old key (the one in
`wallet.pkw`) spends it. Nothing for you to do until you want to spend.

## Long version

### Genesis bundling

`genesis.Build(cfg)` reads the supplied v1 `sumary.psk` and emits one
output per non-empty account:

```
Output {
  Features      = Legacy
  Commit        = Pedersen(balance, deterministic_blinding(address))
  LegacyAddress = "N…"
  LegacyAmount  = balance
}
```

Because the blinding factor is publicly derivable
(`SHA-256("NosoX legacy blind " + address)`), any node can verify the
commitment without secret information. The legacy output is NOT private
until first spend.

### Determinism

Two independent runs of `genesis.Build()` over the same v1 summary
produce the same genesis hash. The test suite asserts this against the
real `sumary_59238.psk` shipped in the v1 repo:

```
3561 legacy outputs, 2,971,803.9073 NOSO carried,
hash 3a59a5392e8e7f9ee8ad1a02c9db684a56808c786a36e519dcab5b0ab4f22f07
```

So any forker can produce the same genesis from the same snapshot.

### Lost-key holders

A 1:1 airdrop does not save lost keys. If the original `wallet.pkw`
private key is gone, the carried balance is locked in its commitment
forever. The network has no quorum-restore mechanism; this is intentional
for security and trust-minimization.

### Spending a legacy UTXO

The wallet builds a transaction with one Legacy `Input` carrying:

```
Input {
  Features     = Legacy
  Commit       = the legacy commit (looked up by address)
  LegacySig    = ECDSA(SHA-1) signature by the original secp256k1 key
                 over "NOSOX-LEGACY-SPEND <addr> <hex(commit)> <height>"
  LegacyAddr   = the original "N…" address
  LegacyAmount = the carried balance
}
```

and one or more native MW outputs (Pedersen commitments + range proofs)
that sum to the same balance minus fees. After the transaction confirms,
the legacy output is gone from the UTXO set and the recipient holds
normal MW outputs — private from that point on.

### Forkers

If you don't want to carry forward old balances:

```bash
nosoxd -data ./nosox     # leave -genesis-summary unset
```

The genesis block then contains zero outputs and the network starts
truly empty. Use this for testnets or independent forks.
