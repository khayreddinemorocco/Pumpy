# MintOS delivery roadmap

The repository is named **Pumpy**. The product, program, and CI identity are **MintOS**.

## Delivery phases

1. **Foundation** — monorepo, web shell, developer tooling, CI.
2. **Data and security** — Supabase schema, RLS, server trust boundaries, migrations and structural database tests.
3. **Wallet and chain integration** — wallet adapter, signature-based ownership verification, devnet RPC.
4. **Token creation** — reviewed Anchor program, token metadata, launch lifecycle.
5. **Bonding curve and trading** — pricing math, buy/sell instructions, slippage and transaction handling.
6. **Accounts and community** — profiles, activity, referrals, rewards ledger.
7. **Operations console** — moderation, token controls, analytics, audit trail.
8. **Quality and security** — unit/integration tests, adversarial tests, independent audit remediation.
9. **Devnet beta** — deployment scripts, monitoring, test users, incident procedures.
10. **Production readiness** — legal/compliance review, operational controls, audit sign-off, explicit launch approval.

## Release gates

- A phase is not complete merely because placeholder files exist.
- Smart-contract math and authorization require automated tests.
- Service-role secrets must remain server-side.
- Wallet addresses are not proof of ownership; signed challenges must be verified.
- No mainnet deployment or real-value launch without independent security review and explicit owner approval.
- Do not store private keys or seed phrases in this repository or application.

## Current status

- Phase 1 foundation is present on `feature/mintos-foundation`.
- Phase 2 schema, ownership policies, trigger hardening, and structural pgTAP checks are implemented in the branch. They still require execution against a local Supabase stack and review before any live migration.
- Phases 3–10 remain in progress/planned until implemented and verified.

## CI and deployment gate

- `.github/workflows/mintos-ci.yml` invokes the reusable `mintos-validation.yml` workflow.
- The validation gate installs dependencies, verifies the dependency tree, runs an npm security audit (high severity and above), runs TypeScript checks, and builds the web application.
- Any future deployment workflow must call `./.github/workflows/mintos-validation.yml` in a job named `validation`, then declare `needs: validation` on every deployment job.
- Do not add a deployment job that bypasses this gate. Protect the production environment with required reviewers and restrict deployment branches in GitHub settings.
- npm caching remains disabled until a lockfile is committed. Before relying on reproducible CI, generate and commit the workspace `package-lock.json`, then switch dependency installation to `npm ci` and enable caching.
