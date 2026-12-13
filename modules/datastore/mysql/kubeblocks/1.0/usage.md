# mysql / kubeblocks

## Select when
- You want MySQL running inside your Kubernetes cluster, managed by the KubeBlocks operator from the `kubeblocks_operator` input: replication with failover, a read-only service over the secondaries, and volume-snapshot backups and restore.
- Works on any cloud with a Kubernetes cluster. Pick a managed flavor (`mysql/aws-rds`, `mysql/aws-aurora`, `mysql/gcp-cloudsql`, `mysql/azure-flexible-server`) when you do not want to operate the database yourself, or `mysql/logical` to reuse an existing one.

## Common overrides
- `spec.mode` and `spec.replicas`: `replication` with 2 replicas (default) for production; `standalone` runs one pod for dev.
- `spec.resources` and `spec.storage.size`: size per pod; `spec.storage.storage_class` empty uses the cluster default.
- `spec.termination_policy`: `DoNotTerminate` for production data; `Delete` (default) and `WipeOut` remove data when the resource is deleted.
- `spec.backup` (override-only): `spec.backup.enabled` with `spec.backup.schedule_cron` and `spec.backup.retention_period` for scheduled volume-snapshot backups.
- `spec.restore` (override-only): `spec.restore.enabled` with `spec.restore.backup_name` builds the cluster from a KubeBlocks backup.
- `spec.high_availability.enable_pdb`: turn on to keep one pod up during node drains (maxUnavailable 1).

## Constraints & gotchas
- The KubeBlocks operator (with its MySQL addon) must be deployed first; the cluster CR fails without its CRDs.
- `spec.storage.size` can only grow, and only when the StorageClass allows volume expansion; KubeBlocks expands the PVCs itself.
- In standalone mode the reader interface falls back to the writer.
- A restore creates a new cluster from the backup; it never overwrites a running one, and the apply waits until the cluster reports Running.
- Credentials are read from the root account secret KubeBlocks creates after the cluster comes up, so the first apply waits for it.
- Services are ClusterIP only. Pods are scheduled on the `node_pool` input's nodes with its taints tolerated; anti-affinity is soft.

## Decisions
### The cluster CR is applied through a generic resource module
- **Decision:** the KubeBlocks Cluster is created with the `any-k8s-resource` utility module, not a typed `kubernetes_manifest`.
- **Why:** to avoid plan-time CRD validation (`main.tf` comment on `module "mysql_cluster"`), so a plan works before the operator's CRDs exist.

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
