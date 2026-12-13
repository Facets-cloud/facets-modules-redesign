# postgres / gcp-cloudsql

## Select when
- You need managed PostgreSQL on GCP: a regional (HA) Cloud SQL instance on the network's private services connection, with 7 daily backups, point-in-time recovery and optional read replicas.
- Pick `postgres/kubeblocks` to run PostgreSQL in GKE, or `postgres/logical` to reuse an existing instance.

## Common overrides
- `spec.sizing.tier`: shared-core (`db-f1-micro`, `db-g1-small`, dev only, no SLA) or custom machine types; `db-n1-standard-*` tiers are not supported for PostgreSQL.
- `spec.sizing.disk_size`: initial SSD size; the disk auto-grows up to twice that.
- `spec.sizing.read_replica_count`: the reader interface uses the first replica, else the primary.
- `spec.network_config.ipv4_enabled` with `spec.network_config.authorized_networks`: add a public IP reachable only from the listed CIDRs. Off by default.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_instance_id` and the source's credentials clones the source into a new instance.
- `spec.imports` (override-only): `spec.imports.import_existing` with the instance, database and user import IDs and `spec.imports.master_password` adopts existing resources.

## Constraints & gotchas
- The network input's VPC must already have a private services connection; the module does not create one.
- When a public IP is enabled, the interfaces use it instead of the private IP.
- After creation the instance ignores changes to disk size, database flags, labels and SSL mode; `spec.network_config.require_ssl` applies only at creation.
- Instance, database and user have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply. Replicas must be deleted before the primary can be.
- Disabling or deleting the resource destroys the instance and data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Deletion protection is off. Export or back up the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
