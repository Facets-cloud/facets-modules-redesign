# prometheus / k8s_standard

## Select when
- A Kubernetes cluster needs its monitoring stack: kube-prometheus-stack (Prometheus Operator, Prometheus, Alertmanager, Grafana, kube-state-metrics) plus a Pushgateway, on the `kubernetes_node_pool_details` node pool.
- Deploy it once per cluster; modules such as `monitoring/mongo`, `alert_rules/prometheus` and `grafana_dashboards/k8s` take its output to register ServiceMonitors, alert rules and dashboards.

## Common overrides
- `spec.prometheus.size` and `spec.alertmanager.size`: CPU, memory and PVC size; raise `spec.prometheus.size.volume` for long retention or many series.
- `spec.values`: extra kube-prometheus-stack values. Alertmanager receivers, `global` and `route` under `alertmanager.config` are merged with the Facets defaults.
- `spec.grafana.random_admin_password` and `spec.grafana.anonymous_role`: opt-in hardening. The defaults keep the well-known `admin`/`prom-operator` login and anonymous Editor access.
- `spec.enable_crds`: set false only when the Prometheus Operator CRDs are installed by something else.

## Constraints & gotchas
- `spec.prometheus.retention` is not read: the module looks up a top-level `retention` key, so retention stays 100d.
- The Facets `default` receiver (an in-cluster webhook and the control plane's alerts endpoint) is always appended to the Alertmanager receivers, and the route's default receiver is `default` unless `spec.values` overrides it.
- The chart's default alerting rules are off (`defaultRules.create: false`); rules come from monitoring modules.
- Pods only get the node pool's node selector and taints as tolerations; there are no other defaults. `spec.node_selector` and `spec.tolerations` are not read.
- The Prometheus and Alertmanager PVCs are created by the module first and bound by name, so their size is set by `spec.prometheus.size.volume` and `spec.alertmanager.size.volume` at creation.
- The chart version (79.1.1) and the operator's TLS and admission webhooks (off) are fixed in the module.

## Decisions
### Grafana hardening is opt-in
- **Decision:** `random_admin_password` defaults to false and `anonymous_role` to Editor.
- **Why:** the defaults keep today's behaviour, since the control-plane UI documents the `admin`/`prom-operator` login (`locals.tf` comment above the Grafana settings).
- **Applies to:** `spec.grafana.random_admin_password`, `spec.grafana.anonymous_role`

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
