# sqs / standard

## Select when
- An AWS workload needs an SQS queue, standard or FIFO, encrypted by default, with an optional dead-letter queue and redrive, plus producer and consumer IAM policies to attach to IRSA roles.

## Common overrides
- `spec.queue_config.visibility_timeout_seconds`: set above the consumer's worst-case processing time, or messages are redelivered while still being processed.
- `spec.queue_config.receive_wait_time_seconds`: up to 20 for long polling, which cuts empty receives and cost.
- `spec.queue_config.message_retention_seconds`: default 4 days, maximum 14.
- `spec.dlq_config.enable_dlq` with `spec.dlq_config.max_receive_count`: move poison messages aside after that many receives.
- `spec.queue_config.fifo_queue`: strict ordering and exactly-once processing; `spec.queue_config.content_based_deduplication` removes the need for deduplication IDs.
- `spec.import_existing` with `spec.imports`: adopt an existing queue (and DLQ) through the CP import flow.

## Constraints & gotchas
- The queue has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the queue and every message in it: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Drain it and move producers and consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- `spec.queue_config.fifo_queue` cannot be changed on an existing queue; switching it means a new queue. The DLQ is FIFO when the main queue is.
- The queue name is generated from the environment and resource name; FIFO queues get the required `.fifo` suffix.
- With a customer-managed `spec.encryption_config.kms_key_id`, the generated IAM policies include `kms:Decrypt` and `kms:GenerateDataKey`.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
