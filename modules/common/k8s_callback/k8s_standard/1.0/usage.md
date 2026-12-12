# k8s_callback / k8s_standard

## Select when
- A cluster that Facets did not create through a module that registers itself (for example an OVH cluster) must be registered with the Facets control plane so it can deploy to it: the module creates a `cluster-admin` service account and posts its token to the control plane.

## Common overrides
- None: the module has no spec fields. Wire `inputs.kubernetes_details` to the cluster to register.

## Constraints & gotchas
- It creates `facets-admin` in `kube-system`, bound to `cluster-admin`, plus a long-lived token secret `facets-admin-token`. Anyone who can read secrets in `kube-system` gets cluster-admin.
- The callback is a `curl` from the release runner to `https://$TF_VAR_cc_host/cc/v1/clusters/<environment_id>/credentials` with `TF_VAR_cc_auth_token`, so it only works inside a Facets release.
- The callback runs again only when the cluster endpoint, the token or the environment ID changes; `curl` runs without `-f`, so an HTTP error response from the control plane does not fail the apply, so check the cluster in the control plane after the first release.
- Only one instance per cluster: the service account, binding and secret names are fixed.
- It reads `cluster_endpoint` from the top level of `inputs.kubernetes_details`.
- No spec and no outputs.

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
