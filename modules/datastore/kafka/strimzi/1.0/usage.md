# kafka / strimzi

## Select when
- Kafka should run inside a Kubernetes cluster through the Strimzi operator (`strimzi-operator/helm`) in KRaft mode, with SCRAM-SHA-512 authentication and an admin user.
- For managed Kafka use `kafka/aws-msk`, `kafka/gcp-msk` or `kafka/vultr`. Create topics with `kafka_topic/strimzi`.

## Common overrides
- `spec.version_config.kafka_version`: `4.0.0` (default), `4.1.0` or `3.9.0`; must be supported by the installed operator.
- `spec.sizing.replica_count` (default 3), `spec.sizing.resources.cpu` / `memory` (requests equal limits), `spec.sizing.storage_size` (default `10Gi`).
- `spec.listeners.plain_enabled` (9092) and `spec.listeners.tls_enabled` (9093); both use SCRAM-SHA-512.
- `spec.config`: replication factors and min ISR; lower them below 3 / 2 only with fewer replicas.

## Constraints & gotchas
- Everything is created in the operator's namespace (`inputs.strimzi_operator`), not the environment namespace.
- Every replica is both controller and broker (one node pool named `dual-role`).
- Volumes are kept when the cluster is deleted (`deleteClaim: false`); remove the PVCs by hand to free the storage.
- Increasing `spec.sizing.storage_size` needs a StorageClass that allows expansion; shrinking is not possible.
- The admin user `<instance>-<admin_username>` has `All` on every topic, group, transactional ID and the cluster. Its password is generated and stored in Terraform state and in the output.
- Listeners are internal only; there is no access from outside the cluster.
- Brokers are pinned to `inputs.node_pool` (node affinity and tolerations).

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
