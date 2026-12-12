# postgres / azure-flexible-server

## Select when
- You need managed PostgreSQL on Azure: Azure Database for PostgreSQL Flexible Server, VNet-integrated through the network module's PostgreSQL subnet and private DNS zone, with 7-day backups and optional read replicas.
- Pick `postgres/kubeblocks` to run PostgreSQL in AKS, or `postgres/logical` to reuse an existing server.

## Common overrides
- `spec.version_config.tier` and `spec.sizing.sku_name`: pick a SKU from the chosen tier; `spec.sizing.storage_gb` sets storage.
- `spec.version_config.database_name`: a custom name creates that database; `postgres` (default) uses the built-in system database, which the module does not manage.
- `spec.sizing.read_replica_count`: replicas get the primary's SKU and storage.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_server_id` and an RFC 3339 `spec.restore_config.restore_point_in_time` creates a new server by point-in-time restore.
- `spec.imports` (override-only): full Azure resource IDs in `spec.imports.flexible_server_id` and `spec.imports.postgres_database_id` (a custom database, never `postgres`) adopt an existing server.

## Constraints & gotchas
- The network input must provide the PostgreSQL delegated subnet and private DNS zone; the plan fails without them.
- After creation the server ignores changes to version, SKU, storage, credentials, backup and network settings; editing those spec fields does nothing.
- High availability is always off and geo-redundant backup is off, both fixed in `locals.tf`.
- On restore no database is created; all databases come from the source.
- Server, database and replicas have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the server, replicas and data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Back up the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete. Server names are capped at 63 characters and replica names shortened to fit `-r<n>`.

## Decisions
### High availability is disabled
- **Decision:** zone-redundant HA is turned off for every server.
- **Why:** to avoid Multi-Zone HA issues, a known limitation of Azure PostgreSQL Flexible Server (`locals.tf` comment with a link to the Azure HA docs).

### The postgres system database is never managed
- **Decision:** no database resource is created when the name is `postgres` or when restoring.
- **Why:** `postgres` always exists, cannot be deleted through the API and goes away with the server; a restore brings all databases with it (`main.tf` comment on the database resource).
- **Applies to:** `spec.version_config.database_name`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
