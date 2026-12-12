# redis / aws-elasticache

## Select when
- You need managed Redis on AWS: an ElastiCache replication group (cluster mode disabled) in the VPC's private subnets, with encryption at rest and in transit, an auth token and daily snapshots.
- Pick `redis/kubeblocks` to run Redis in Kubernetes, or `redis/logical` to reuse an existing cache.

## Common overrides
- `spec.version_config.node_type`: size per node.
- `spec.sizing.num_cache_nodes`: 2 or more turns on Multi-AZ and automatic failover; 1 runs a single node without failover.
- `spec.sizing.snapshot_retention_limit`: days of automatic snapshots (default 7).
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_snapshot` with `spec.restore_config.snapshot_name` seeds a new cluster from a snapshot; the plan fails if the name is missing.
- `spec.imports` (override-only): `spec.imports.import_existing` with the cluster, subnet group and security group IDs and `spec.imports.auth_token` adopts an existing cluster.

## Constraints & gotchas
- Clients must connect with TLS and the auth token; there is no non-TLS port.
- Changes are applied in the next maintenance window (Sunday 05:00–07:00 UTC), not immediately.
- After creation, `spec.restore_config.snapshot_name` and auth settings are ignored; changing them does nothing.
- The replication group has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the replication group and its data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. No final snapshot is taken and the automatic snapshots go with it. Take a manual snapshot and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- The security group allows 6379 only from the VPC CIDR.
- The auth token is generated and kept in Terraform state; on import the token from `spec.imports.auth_token` is used.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
