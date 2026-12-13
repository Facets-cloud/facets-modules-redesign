# pubsub / gcp

## Select when
- A GCP workload needs a Pub/Sub topic, optionally with one pull subscription (`<topic>-sub`), in the cloud account's project.
- For multiple subscriptions, push delivery, dead-lettering or ordering, this flavor is too small; manage those separately.

## Common overrides
- `spec.message_retention_duration`: topic retention, default 7 days (`604800s`).
- `spec.create_subscription`: false creates only the topic.
- `spec.subscription_ack_deadline`: seconds a consumer has to acknowledge (default 10); raise it for slow handlers to avoid redelivery.

## Constraints & gotchas
- The topic name is always `<resource name>-<environment unique name>`; it cannot be set from the spec.
- Name changes on the topic and subscription are ignored, so existing topics from older implementations keep their names.
- There is no `prevent_destroy`; deleting the resource deletes the topic and the subscription with its backlog.
- IAM for publishers and subscribers is not managed here; grant it to the workload's service account.

## Decisions
### Topic names are never taken from the spec
- **Decision:** the topic name is derived from the resource and environment names only.
- **Why:** keeps names unique per environment (`main.tf` comment "never allow spec-based naming override").

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
