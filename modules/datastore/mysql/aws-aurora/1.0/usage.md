# mysql / aws-aurora

## Select when
- You need managed MySQL on AWS with Aurora storage and fast failover: an Aurora MySQL cluster with one writer and optional reader instances in the VPC's private subnets, encrypted, 7-day backups.
- Pick `mysql/aws-rds` for a plain RDS MySQL instance (cheaper, Multi-AZ standby), `mysql/kubeblocks` to run MySQL in Kubernetes, or `mysql/logical` to reuse an existing instance.

## Common overrides
- `spec.sizing.instance_class` and `spec.sizing.read_replica_count`: writer and reader size and count; readers sit behind the reader endpoint.
- `spec.version_config.engine_version`: set at creation; default Aurora MySQL 3 (8.0).
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_snapshot_identifier` and the snapshot's `master_username`/`master_password` builds a new cluster from a manual snapshot.
- `spec.imports` (override-only): `spec.imports.import_existing` with the cluster, writer and comma-separated reader identifiers and `spec.imports.master_password` adopts an existing cluster.

## Constraints & gotchas
- `spec.sizing.min_capacity` and `spec.sizing.max_capacity` set the Serverless v2 range, but the instances use the provisioned `spec.sizing.instance_class`, so they only take effect for `db.serverless` instances.
- After creation the cluster ignores changes to engine version, database name, credentials, subnet group and security groups; edits to those fields do nothing. Instance class and reader count changes apply.
- When restoring, engine version, database name and credentials come from the snapshot; the spec values are ignored.
- Cluster, instances, subnet group and security group have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the cluster and its data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Deletion protection is off and no final snapshot is taken (`skip_final_snapshot`). Take a manual snapshot and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- The security group allows 3306 only from the VPC CIDR. The password is generated and kept in Terraform state (no Secrets Manager).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
