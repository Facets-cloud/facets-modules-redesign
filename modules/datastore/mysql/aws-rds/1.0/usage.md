# mysql / aws-rds

## Select when
- You need a managed MySQL instance on AWS: RDS MySQL, Multi-AZ, encrypted, private, 7-day backups, with optional read replicas and storage autoscaling.
- Pick `mysql/aws-aurora` for Aurora's storage and failover, `mysql/kubeblocks` to run MySQL in Kubernetes, or `mysql/logical` to reuse an existing instance.

## Common overrides
- `spec.sizing.instance_class`, `spec.sizing.allocated_storage` and `spec.sizing.max_allocated_storage` (0 disables autoscaling): size for the workload.
- `spec.sizing.read_replica_count`: up to 5 replicas; the reader interface points at the first one.
- `spec.version_config.version`: 5.7, 8.0 or 8.4 (default), chosen at creation.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_db_instance_identifier` and the source's credentials restores the source's latest restorable time into a new instance.
- `spec.imports` (override-only): `spec.imports.import_existing` with the instance identifier, subnet group, security group and `spec.imports.master_password` adopts an existing instance.

## Constraints & gotchas
- After creation the instance ignores changes to engine version, storage type, encryption, credentials, database name, subnet group and security groups; edits to those fields do nothing. Instance class, storage size and replica count apply.
- All resources have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the instance, its replicas and data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Deletion protection is off and no final snapshot is taken. Take a manual snapshot and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- If a security group with the module's name already exists in the VPC, it is reused instead of created.
- On import, new replicas get an `-imp-replica-N` suffix so they do not clash with existing unmanaged replicas.
- Performance Insights is off on `db.t3.micro` and `db.t3.small`. The security group allows 3306 only from the VPC CIDR. The password is generated and kept in Terraform state (no Secrets Manager).

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
