# kafka_topic / gcp-msk

## Select when
- You need a topic on a Google Cloud Managed Kafka cluster created by `kafka/gcp-msk`.
- For Strimzi clusters use `kafka_topic/strimzi`.

## Common overrides
- `spec.partition_count` (1 to 1000, default 1): can only be increased.
- `spec.replication_factor` (1 to 5, default 3).
- `spec.configs`: topic settings as key-value pairs, for example `cleanup.policy: compact`, `retention.ms`, `compression.type`.

## Constraints & gotchas
- The topic name is the resource name.
- The topic has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the topic and its messages: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Move producers and consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- Lowering `spec.partition_count` is rejected by Kafka.
- `inputs.vpc_network` is required by the schema but not used.

## Decisions
### Topics are protected from deletion
- **Decision:** the topic has `prevent_destroy`.
- **Why:** added in PR #171 (commit 39eac45e) so a blueprint change cannot replace a topic and lose its data. It does not stop disabling or deleting the resource, which destroys the topic.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
