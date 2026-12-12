# mysql / azure-flexible-server

## Select when
- You need managed MySQL on Azure: Azure Database for MySQL Flexible Server, VNet-integrated through the network module's MySQL subnet and private DNS zone, with geo-redundant 7-day backups.
- Pick `mysql/kubeblocks` to run MySQL in AKS, or `mysql/logical` to reuse an existing server.

## Common overrides
- `spec.sizing.sku_name`, `spec.sizing.storage_gb`, `spec.sizing.iops`: size at creation. A General Purpose or Memory Optimized SKU turns on zone-redundant HA and allows replicas.
- `spec.sizing.read_replica_count`: replicas are created only on non-Burstable SKUs; with a Burstable SKU it must be 0.
- `spec.version_config.charset` and `spec.version_config.collation`: for the initial database.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_server_id` and an ISO 8601 `spec.restore_config.restore_point_in_time` creates a new server by point-in-time restore.
- `spec.imports` (override-only): full Azure resource IDs in `spec.imports.server_id` and `spec.imports.database_id` adopt an existing server and database.

## Constraints & gotchas
- The network input must come from a network module with `database_config.enable_mysql_flexible_subnet = true`; the plan fails without its MySQL subnet and DNS zone.
- After creation the server ignores changes to version, SKU, storage, credentials, backup, HA and network settings, and the database ignores charset and collation; editing those fields does nothing.
- Server, database and replicas have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the server, replicas and data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Back up the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- A restore inherits credentials and databases from the source; the spec's database is not created.
- Server names are capped at 63 characters and replica names are shortened to fit `-r<n>`.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
