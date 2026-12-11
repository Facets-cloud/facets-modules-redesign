# notification_channel / gcp

## Select when
- GCP Cloud Monitoring alert policies need somewhere to send alerts: this creates email, Slack, webhook and PagerDuty notification channels in the cloud account's project and exposes their IDs, typically for `alert_policy/gcp`.
- For Prometheus/Alertmanager routing inside a cluster, configure receivers on the Prometheus module instead.

## Common overrides
- `spec.channels`: one entry per channel, keyed by a lowercase name, with `type` and its required field: `email_address` (email), `channel` and `auth_token` (slack), `url` (webhook) or `service_key` (pagerduty).
- `spec.channels.<key>.enabled`: false keeps the channel but stops notifications.
- Put Slack tokens and PagerDuty keys in blueprint secrets and reference them, not plain text.

## Constraints & gotchas
- Required fields per type are not enforced by the schema; a missing one fails at apply.
- `display_name` defaults to `<resource name>-<key>`.
- Renaming a channel key deletes that channel and creates a new one with a new ID, so alert policies referencing the old ID must be updated.
- The module enables the Monitoring API and leaves it enabled on destroy.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
