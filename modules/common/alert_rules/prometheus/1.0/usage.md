# alert_rules / prometheus

## Select when
- You need custom Prometheus alerting rules for a service or datastore on a cluster that runs the Prometheus Operator (`prometheus/k8s_standard`). The module renders one `PrometheusRule` with your groups and rules.
- For GCP Cloud Monitoring alerts use `alert_policy/gcp`.

## Common overrides
- `spec.alert_groups`: one key per rule group; each group's `rules` is keyed by the alert name.
- `spec.alert_groups.<group>.rules.<alert>.expression`: the PromQL condition, and `duration` (Prometheus `for`, default `5m`).
- `spec.alert_groups.<group>.rules.<alert>.severity`: `critical`, `warning` (default) or `info`; Alertmanager routing usually keys on it.
- `spec.alert_groups.<group>.rules.<alert>.disabled`: silences one rule without deleting its definition.
- `spec.alert_groups.<group>.rules.<alert>.resource_type` / `resource_name`: set them so the alert is attributed to a Facets resource.

## Constraints & gotchas
- The rule is created in the Prometheus namespace from `inputs.prometheus`, not in the environment namespace, and carries `release: <prometheus_release>`; without that label the operator ignores it.
- Labels you set are merged first and system labels last, so `severity`, `alert_type`, `alert_group`, `namespace`, `resource_type` and `resource_name` cannot be overridden through `labels`.
- `summary` is required on every rule; the plan fails without it.
- The release does not wait for Prometheus to load the rule (`wait = false`); check the rule in Prometheus after release.
- The PrometheusRule goes through the `any-k8s-resource` utility module without a pinned `ref`, so it follows that module's default branch.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
