# gateway_api_crd / default

## Select when
- A cluster needs the Kubernetes Gateway API CRDs (Gateway, HTTPRoute and, in the experimental channel, GRPCRoute), for example before an `ingress/nginx_gateway_fabric_*` controller or cert-manager Gateway support.
- Skip it on clusters where the provider already manages Gateway API CRDs.

## Common overrides
- `spec.version`: `v1.4.1` (default), `v1.4.0`, `v1.3.0` or `v1.2.0`.
- `spec.channel`: `experimental` (default, includes GRPCRoute) or `standard`.

## Constraints & gotchas
- The CRDs are applied by a Job running `kubectl apply --server-side -f` against the GitHub release URL, so the cluster needs egress to github.com and the Job must finish within 5 minutes.
- The Job's service account gets a ClusterRole that can create and update any CRD in the cluster.
- Removing the module or choosing an older version does not remove or downgrade installed CRDs.
- The Job runs on the node pool from `inputs.kubernetes_node_pool_details`.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
