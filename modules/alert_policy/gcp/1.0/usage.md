# alert_policy / gcp

## Select when
- A GCP project needs Cloud Monitoring alert policies on a metric crossing a threshold or a metric going absent, for example Cloud Run job failures, queue depth or duration.
- Every policy notifies all channels from a `notification_channel/gcp` resource. For Prometheus alerts on Kubernetes workloads use `alert_rules/prometheus`.

## Common overrides
- `spec.policies`: one entry per policy, keyed by a lowercase name (`^[a-z][a-z0-9-]*$`). Set `display_name`, `condition.metric_type` and `condition.filter` for each.
- `spec.policies.<name>.condition.type`: `metric_threshold` (default) compares against `threshold` with `comparison`; `metric_absence` fires when the metric stops reporting for `duration`.
- `spec.policies.<name>.condition.aggregation`: defaults to 60s `ALIGN_SUM` / `REDUCE_SUM`. Use `ALIGN_RATE` or `ALIGN_MEAN` for gauges, and `group_by_fields` to alert per job or service.
- `spec.policies.<name>.severity`, `enabled`, `documentation` (markdown runbook shown in the incident), `auto_close` (default `86400s`).

## Constraints & gotchas
- Each policy has exactly one condition. `combiner` exists in the schema but only matters with several conditions, so it has no effect here.
- The filter is built as `metric.type="<metric_type>" AND <filter>`; do not repeat `metric.type` in `condition.filter`.
- Every policy goes to every channel in `inputs.notification_channels`; there is no per-policy routing.
- The module enables `monitoring.googleapis.com` and never disables it on destroy.
- Environment cloud tags are merged into each policy's `user_labels`; GCP label keys and values must be lowercase, so a policy label with capitals fails the apply.
- Renaming a policy key destroys and recreates that policy under a new ID.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
