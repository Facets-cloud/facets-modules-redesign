# kafka_topic / strimzi

## Select when
- You need topics on a Strimzi Kafka cluster from `kafka/strimzi`; the Strimzi Topic Operator creates them from `KafkaTopic` resources.
- For Google Managed Kafka use `kafka_topic/gcp-msk`.

## Common overrides
- `spec.topics`: one entry per topic, keyed by the topic name, with `partitions` (default 1), `replication_factor` (default 1) and `config` (for example `retention.ms`, `cleanup.policy`).

## Constraints & gotchas
- The default `replication_factor` of 1 keeps a single copy; set 3 for a three-broker cluster.
- Partitions can only be increased. Changing `replication_factor` on an existing topic needs Cruise Control on the cluster.
- Topics are created in the Kafka cluster's namespace and labelled with its name (`strimzi.io/cluster`), both from `inputs.kafka_cluster`.
- Removing a topic from `spec.topics` deletes the `KafkaTopic` and, through the Topic Operator, the topic and its data.
- All topics of one resource are applied as one Helm release through the `any-k8s-resources` utility module (no pinned `ref`).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
