# eck-operator / helm

## Select when
- A cluster needs the Elastic Cloud on Kubernetes operator to run Elasticsearch, Kibana or other Elastic resources. The module installs the `eck-operator` chart 3.1.0 from `https://helm.elastic.co`.
- One operator per cluster serves all namespaces; the Elastic resources themselves are created by other modules or manifests.

## Common overrides
- `spec.resources`: required, operator CPU and memory requests and limits (defaults 100m/1 CPU, 150Mi/1Gi).
- `spec.namespace`: operator namespace (default `elastic-system`), created if missing.
- `spec.helm_values`: merged over the module's values; a top-level key replaces the module's whole value for that key.

## Constraints & gotchas
- The chart version is fixed at 3.1.0; upgrading needs a module change.
- The release is named after the instance; a second instance in the same cluster installs a second operator and webhook that conflict with the first.
- The release is `atomic`: a failed install or upgrade within 600s is rolled back.
- CRDs are installed with the chart (`installCRDs: true`); uninstalling the operator can remove them and every Elastic resource in the cluster.
- The operator runs on the node pool from `inputs.node_pool` (node selector and taint tolerations).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
