# mongo / aws-documentdb

## Select when
- You need a MongoDB-compatible managed database on AWS: an Amazon DocumentDB cluster in the VPC's private subnets, encrypted, with 7-day automated backups.
- Pick `mongo/kubeblocks` for real MongoDB in Kubernetes (DocumentDB lacks some MongoDB features), `mongo/logical` to point at an existing shared cluster, or `mongo/cosmosdb` on Azure.

## Common overrides
- `spec.sizing.instance_class` and `spec.sizing.instance_count`: set at creation; `instance_count` above 1 adds read replicas behind the reader endpoint.
- `spec.version_config.engine_version`: `4.0.0` (default) or `5.0.0`.
- `spec.restore_config` (override-only): set `spec.restore_config.restore_from_snapshot` with `spec.restore_config.snapshot_identifier`, `spec.restore_config.master_username` and `spec.restore_config.master_password` to build a new cluster from a snapshot.
- `spec.imports` (override-only): set `spec.imports.import_existing` with `spec.imports.cluster_identifier`, `spec.imports.security_group_id` and `spec.imports.subnet_group_name` to adopt an existing cluster.

## Constraints & gotchas
- `6.0.0` is accepted by the schema but the module deploys `5.0.0` for it.
- After creation the cluster ignores changes to engine version, port, credentials, subnet group, security groups and backup settings, and instances ignore `instance_class` changes; editing those spec fields does nothing. Only `spec.sizing.instance_count` changes take effect.
- Cluster and instances have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the cluster and instances: the resource leaves the configuration, so `prevent_destroy` does not stop the release. A final snapshot is taken. Move consumers off first and check the final snapshot exists afterwards. Order: disable the consumers and the resource → release → verify → delete.
- The created security group allows the port only from the VPC CIDR; there is no public access.
- On import, the password in the outputs is a newly generated one, not `spec.imports.master_password`, and it is never applied to the cluster. Wire consumers to the real credentials separately or rotate.
- The connection string uses `tls=true&replicaSet=rs0&retryWrites=false`; clients need the AWS DocumentDB CA bundle.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
