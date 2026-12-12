# mysql / gcp-cloudsql

## Select when
- You need managed MySQL on GCP: a regional (HA) Cloud SQL instance on private IP only, with 7-day backups, binary logging and optional read replicas.
- Pick `mysql/kubeblocks` to run MySQL in GKE, or `mysql/logical` to reuse an existing instance.

## Common overrides
- `spec.sizing.tier` and `spec.sizing.disk_size`: chosen at creation; the disk auto-grows.
- `spec.sizing.read_replica_count`: up to 5; the reader interface uses the first replica, else the primary.
- `spec.version_config.version`: 5.7, 8.0 (default) or 8.4, chosen at creation.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_instance_id` and the source's credentials clones the source into a new instance.
- `spec.imports` (override-only): `spec.imports.import_existing` with `projectId/instanceName`-style names for the instance, database, root user and up to three replicas adopts existing resources.

## Constraints & gotchas
- The network input's VPC must already have a private services connection; the module does not create one and has no public IP.
- After creation the instance ignores changes to version, tier, disk, flags, availability, backup, IP and maintenance settings; edits to `spec.sizing.tier` and `spec.version_config.version` do nothing.
- The root password is generated once and never regenerated.
- Instances, database and user have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply. Replicas must be deleted before the primary can be.
- Disabling or deleting the resource destroys the instances and data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Deletion protection is off. Export or back up the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
