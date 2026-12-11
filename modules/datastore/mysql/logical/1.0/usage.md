# mysql / logical

## Select when
- Several services should share one already provisioned MySQL instance: this flavor re-exposes the selected datastore's `@facets/mysql` outputs, optionally pointed at a logical database. It creates no cloud resources and needs no provider.
- To create the instance itself, use a real flavor (`mysql/aws-rds`, `mysql/aws-aurora`, `mysql/gcp-cloudsql`, `mysql/azure-flexible-server`, `mysql/kubeblocks`).

## Common overrides
- `spec.source`: the existing mysql resource to re-expose. Override it per environment to point each environment at its own shared instance.
- `spec.database_name`: set to target a logical database; the connection string is rebuilt for that database on the same host and port. Empty passes the source through as is.

## Constraints & gotchas
- The database is not created and no user or grant is added; create it on the shared instance first, and the consumer uses the source's credentials.
- Changes to the source (credential rotation, endpoint change) flow through on the next release of this resource and its consumers.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
