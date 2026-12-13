# grafana_dashboards / k8s

## Select when
- Grafana from `prometheus/k8s_standard` should show your own dashboards: paste dashboard JSON exported from Grafana and the module stores each as a ConfigMap that the Grafana sidecar imports.

## Common overrides
- `spec.dashboards`: one entry per dashboard with `json` (the exported model), `name` and `folder` (default `General`).

## Constraints & gotchas
- ConfigMaps go into the Prometheus namespace from `inputs.prometheus` and carry `grafana_dashboard: "1"`; the Grafana sidecar must watch that label in that namespace.
- A ConfigMap is limited to 1 MiB, so very large dashboard JSON fails the apply.
- Dashboards edited in the Grafana UI are overwritten when the ConfigMap changes; edit the JSON here instead.
- The JSON is not validated; broken JSON is ignored by Grafana.
- Each ConfigMap is named `<instance>-<dashboard key>`; renaming a key deletes and recreates that dashboard's ConfigMap.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
