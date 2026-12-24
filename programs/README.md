# MintOS Solana program

The Anchor program will live in programs/mintos once the workspace and toolchain are configured.

## Required design before implementation

- Specify token mint authority and lifecycle.
- Define bonding-curve invariant, fee schedule, rounding, and overflow behavior.
- Define buy/sell account constraints and slippage protection.
- Define pause/emergency controls and authority transfer or revocation.
- Define treasury custody and withdrawal rules.
- Define event schema and indexer expectations.

## Required tests

- Unit tests for pricing and integer arithmetic, including boundary values.
- Integration tests for create, buy, sell, pause, and invalid authority paths.
- Property/fuzz tests for conservation and monotonicity invariants.
- Adversarial tests for account substitution, replay, overflow, and unauthorized access.

Do not deploy a placeholder program ID or treat this documentation as a production contract. Mainnet deployment requires an independent audit and explicit approval.
