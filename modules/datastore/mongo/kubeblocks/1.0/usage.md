# mongo / kubeblocks

## Select when
- You want MongoDB (Percona Server for MongoDB) running inside your Kubernetes cluster, managed by the KubeBlocks operator from the `kubeblocks_operator` input: replica set with automatic failover, volume-snapshot backups and restore.
- Works on any cloud with a Kubernetes cluster. Pick a managed flavor (`mongo/aws-documentdb`, `mongo/cosmosdb`, `mongo/ovh`) when you do not want to operate the database yourself, or `mongo/logical` to reuse an existing one.

## Common overrides
- `spec.mode` and `spec.replicas`: `replication` with 3 replicas (default) for production; `standalone` runs a single pod for dev.
- `spec.resources` and `spec.storage.size`: size per pod; `spec.storage.storage_class` empty uses the cluster default.
- `spec.termination_policy`: `DoNotTerminate` for production data; `Delete` (default) and `WipeOut` remove data when the resource is deleted.
- `spec.backup` (override-only): `spec.backup.enabled` with `spec.backup.schedule_cron` and `spec.backup.retention_period` for scheduled volume-snapshot backups.
- `spec.restore` (override-only): `spec.restore.enabled` with `spec.restore.backup_name` builds the cluster from a KubeBlocks backup.
- `spec.external_access`: one LoadBalancer service per key (`primary` or `secondary` role), with cloud LB annotations.
- `spec.high_availability.enable_pdb`: turn on to keep quorum during node drains (maxUnavailable 1).

## Constraints & gotchas
- The KubeBlocks operator (with its MongoDB addon) must be deployed first; the cluster CR fails without its CRDs.
- `spec.storage.size` can only grow, and only when the StorageClass allows volume expansion.
- `spec.mongodb_version` supports upgrades only; downgrades are not supported. Sharded clusters are not supported; every deployment uses the `replicaset` topology.
- A restore creates a new cluster from the backup; it never overwrites a running one, and the apply waits until the cluster reports Running.
- `spec.external_access` keys must be at most 15 characters (KubeBlocks service names are limited to 25).
- Credentials are read from the secret KubeBlocks creates after the cluster comes up, so the first apply waits for it.
- Pods are scheduled on the `node_pool` input's nodes with its taints tolerated; anti-affinity is soft.

## Decisions
### The cluster CR is applied through a generic resource module
- **Decision:** the KubeBlocks Cluster is created with the `any-k8s-resource` utility module, not a typed `kubernetes_manifest`.
- **Why:** to avoid plan-time CRD validation (`main.tf` comment on `module "mongodb_cluster"`), so a plan works before the operator's CRDs exist.

## Changelog
### 1.2 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
