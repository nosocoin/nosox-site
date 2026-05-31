---
title: Introduction
description: Why NosoX exists and what it does.
---

# Introduction

NosoX is a privacy-by-default cryptocurrency designed for solo mining
on low-power devices. It evolves the dead Noso v1 chain by:

- Inheriting every old balance into genesis via a 1:1 airdrop.
- Replacing SHA-1+ECDSA address-based transactions with Mimblewimble
  Pedersen commitments + Borromean range proofs.
- Replacing the v1 PoW with **NosoX** = Argon2id at 64 MiB memory.
- Replacing line-based TCP P2P with libp2p + gossipsub.
- Reusing the v1 halving schedule for emission continuity.
