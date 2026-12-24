# MintOS architecture

## Intended components

- Web client: Next.js application in apps/web.
- Authentication: wallet challenge/signature verification before associating a wallet with an account.
- Data plane: Supabase Postgres with RLS for user-owned and public application data.
- Chain plane: Solana program for deterministic launch and trading state transitions.
- Operations: privileged server-side services, audit logs, monitoring, and admin tooling.

## Trust boundaries

1. Browser input is untrusted, including wallet addresses, token metadata, and requested trade amounts.
2. A wallet is authenticated only after a server-generated, expiring challenge is signed and verified.
3. Privileged Supabase credentials are server-only and never use a NEXT_PUBLIC_ prefix.
4. Program instructions validate accounts, ownership, arithmetic bounds, slippage, and state transitions on-chain.
5. Admin actions require server-controlled authorization and must be auditable.

## Transaction lifecycle (target design)

1. Client requests a quote from trusted program state.
2. Client builds and signs a transaction; it never sends a private key to MintOS.
3. Solana program validates the instruction and state at execution time.
4. An indexer or trusted worker observes confirmed transactions and updates derived read models idempotently.
5. UI displays chain-confirmed status and links to the transaction signature.

## Non-goals of the initial scaffold

No token launch, swap execution, wallet login, reward payment, admin mutation, or mainnet deployment is implemented by the landing-page scaffold.
