# kafka / aws-msk

## Select when
- An AWS environment needs a managed Kafka cluster (Amazon MSK, provisioned) reachable from inside the VPC over TLS, with a dedicated KMS key, CloudWatch broker logs and Prometheus exporters.
- For Kafka inside Kubernetes use `kafka/strimzi`; on GCP `kafka/gcp-msk`; on Vultr `kafka/vultr`.

## Common overrides
- `spec.version_config.kafka_version` (default `3.5.1`; `.kraft` versions run without ZooKeeper) and `spec.version_config.instance_type` (default `kafka.m5.large`).
- `spec.sizing.number_of_broker_nodes` (default 3), `spec.sizing.volume_size` (GB, default 100), `spec.sizing.client_subnets_count` (2 or 3).
- `spec.imports`: override-only; adopt an existing cluster by `cluster_arn` and `security_group_id`.

## Constraints & gotchas
- After creation, changes to `spec.version_config`, `spec.sizing` and the broker configuration are ignored (`ignore_changes` on the cluster, for every cluster, not only imported ones). Upgrades and scaling must be done in AWS directly.
- `spec.sizing.number_of_broker_nodes` is the total broker count passed to MSK, not per AZ as its description says; it must be a multiple of `spec.sizing.client_subnets_count`.
- The cluster has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the cluster and every topic and message in it: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Move producers and consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- Clients connect with TLS but no client authentication (no IAM or SASL); the output's `username` and `password` are empty. Anything in the VPC CIDR that can reach ports 9092-9098 can use the cluster.
- Brokers go into the first `spec.sizing.client_subnets_count` private subnets of `inputs.vpc_details`.
- Broker settings are fixed in the module: `auto.create.topics.enable=false`, replication factor 3, `min.insync.replicas=2`. Create topics explicitly.
- The broker log group keeps 7 days.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
