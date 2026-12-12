# kubernetes_cluster / gke

## Select when
- A GCP environment needs a regional GKE Standard cluster with private nodes, a public API endpoint, Calico network policy, workload identity and binary authorization. Add node pools with `kubernetes_node_pool/gcp`.

## Common overrides
- `spec.whitelisted_cidrs`: per environment (override-only); API access allow-list (default `0.0.0.0/0`).
- `spec.auto_upgrade`: default true, STABLE release channel; `spec.maintenance_window.start_time` (UTC, 4-hour daily window).
- `spec.logging_components`: Cloud Logging components; keep `SYSTEM_COMPONENTS`.

## Constraints & gotchas
- `deletion_protection` is false: removing the resource deletes the cluster.
- The default node pool is kept (`remove_default_node_pool = false`, `initial_node_count = 1`).
- Binary authorization enforces the project's singleton policy; a restrictive project policy blocks image pulls.
- Pods and services use the secondary ranges `gke_pods_range_name` / `gke_services_range_name` from `inputs.network_details`; the cluster fails to create without them.
- With `spec.auto_upgrade` false, the release channel is `UNSPECIFIED` and no maintenance window is set.
- Managed Prometheus is off.
- The cluster name is `gke-<name>` and the cluster is regional (control plane across the region's zones).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
