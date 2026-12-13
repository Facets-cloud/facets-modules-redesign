# redis / gcp-memorystore

## Select when
- You need managed Redis on GCP: a Memorystore for Redis instance on the network's private service access, with AUTH always on and TLS by default.
- Pick `redis/kubeblocks` to run Redis in GKE, or `redis/logical` to reuse an existing instance.

## Common overrides
- `spec.sizing.tier` and `spec.sizing.memory_size_gb`: `STANDARD_HA` (default, with a replica and failover, minimum 5 GB) or `BASIC` for dev.
- `spec.version_config.redis_version`: 7.0 or later recommended.
- `spec.security.enable_tls`: true (default) uses port 6378 with server authentication; false uses 6379 unencrypted.
- `spec.imports` (override-only): `spec.imports.import_existing` with `spec.imports.instance_id` adopts an existing instance.

## Constraints & gotchas
- The network input's VPC needs a private service access connection; there is no public access.
- After creation the instance ignores changes to tier, memory size, version, TLS mode, auth and replicas; editing those spec fields does nothing. TLS and tier changes would otherwise need a new instance.
- `spec.restore_config` is not applied; the module never restores from a source instance.
- With TLS on, clients must trust the CA from `attributes.server_ca_certs`.
- The instance has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the instance and its data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Export the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
