# postgres / logical

## Select when
- Several services should share one already provisioned PostgreSQL instance (for example, staging database consolidation): this flavor re-exposes the selected datastore's `@facets/postgres` outputs, optionally pointed at a logical database. It creates no cloud resources and needs no provider.
- To create the instance itself, use a real flavor (`postgres/aws-rds`, `postgres/aws-aurora`, `postgres/gcp-cloudsql`, `postgres/azure-flexible-server`, `postgres/kubeblocks`).

## Common overrides
- `spec.source`: the existing postgres resource to re-expose. Override it per environment to point each environment at its own shared instance.
- `spec.database_name` (override-only): set to target a logical database; the connection string is rebuilt for that database. Empty passes the source connection string through unchanged.

## Constraints & gotchas
- The database is not created and no role or grant is added; create it on the shared instance first, and the consumer uses the source's credentials.
- A rebuilt connection string embeds the username and password.
- Source attributes (such as an instance identifier or ARN) pass through when the source emits them.

## Decisions
### Logical flavor is a pure passthrough
- **Decision:** no resources and no providers; only the source's outputs are re-exposed.
- **Why:** so the same blueprint resource can point at different shared instances per environment, for staging consolidation (`main.tf` header comment).
- **Applies to:** `spec.source`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
