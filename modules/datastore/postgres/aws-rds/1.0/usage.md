# postgres / aws-rds

## Select when
- You need a managed PostgreSQL instance on AWS: RDS PostgreSQL, Multi-AZ, encrypted, private, 7-day backups, with optional read replicas.
- Pick `postgres/aws-aurora` for Aurora's storage and failover, `postgres/kubeblocks` to run PostgreSQL in Kubernetes, or `postgres/logical` to reuse an existing instance.

## Common overrides
- `spec.sizing.instance_class`, `spec.sizing.allocated_storage` and `spec.sizing.read_replica_count`: size for the workload; the reader interface points at the first replica.
- `spec.version_config.engine_version`: chosen at creation; the default parameter group of its major version is used.
- `spec.security_config.deletion_protection`: on by default; turn off only for throwaway environments.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_db_instance_identifier` (a snapshot identifier) and the source's credentials builds a new instance from that snapshot.
- `spec.imports` (override-only): `spec.imports.import_existing` with the instance identifier, subnet group, security group and `spec.imports.master_password` adopts an existing instance.

## Constraints & gotchas
- After creation the instance ignores changes to credentials, snapshot identifier, subnet group and security groups.
- Only the primary is imported; existing replicas stay unmanaged, and new replicas get an `-imp-replica-N` suffix so they do not clash with them.
- All resources have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply. No final snapshot is taken.
- Disabling or deleting the resource destroys the instance, its replicas and data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. If `spec.security_config.deletion_protection` is on, AWS refuses the delete and the release fails partway. Replicas must be removed (`spec.sizing.read_replica_count: 0`) before the primary can be deleted, or AWS returns `InvalidDBInstanceState`. Take a manual snapshot, move consumers off, and turn deletion protection off in its own release first. Order: disable the consumers and the resource → release → verify → delete.
- Performance Insights is on and enhanced monitoring off. The security group allows 5432 only from the VPC CIDR. The password is generated and kept in Terraform state (no Secrets Manager).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
