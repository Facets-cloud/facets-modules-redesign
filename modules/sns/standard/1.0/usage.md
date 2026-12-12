# sns / standard

## Select when
- An AWS workload needs an SNS topic for pub/sub fan-out, standard or FIFO, encrypted by default, with an optional SQS dead-letter queue, plus producer and consumer IAM policies to attach to IRSA roles.
- Subscriptions are not created here; subscribe queues or endpoints from the consuming side.

## Common overrides
- `spec.topic_config.fifo_topic`: strict ordering and deduplication; only SQS FIFO queues can subscribe. `spec.topic_config.content_based_deduplication` removes the need for deduplication IDs.
- `spec.dlq_config.enable_dlq`: creates an SQS DLQ that SNS may write to; attach it to each subscription's redrive policy yourself.
- `spec.encryption_config.kms_key_id`: a customer-managed key instead of the AWS-managed SNS key; the generated IAM policies then include `kms:Decrypt` and `kms:GenerateDataKey`.
- `spec.import_existing` with `spec.imports`: adopt an existing topic (and DLQ) through the CP import flow.

## Constraints & gotchas
- The topic has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the topic and its subscriptions: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Move publishers and subscribers off first. Order: disable the consumers and the resource → release → verify → delete.
- `spec.topic_config.fifo_topic` cannot be changed on an existing topic; switching it means a new topic.
- The topic name is generated from the environment and resource name; FIFO topics get the required `.fifo` suffix.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
