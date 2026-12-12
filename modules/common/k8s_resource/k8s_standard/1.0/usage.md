# k8s_resource / k8s_standard

## Select when
- You need to apply arbitrary Kubernetes manifests (a CRD instance, a NetworkPolicy, a ConfigMap) that no dedicated module covers. Each manifest is applied through a Helm release.
- For Kubernetes Secrets use `kubernetes_secret/k8s_standard`; for ConfigMaps of key-value data `config_map/k8s_standard`; for whole charts `helm/k8s_standard`.

## Common overrides
- `spec.resource`: required, one manifest.
- `spec.additional_resources`: more manifests, keyed by a number (`1`, `2`, ...), applied as a second release.
- `spec.helm_release`: `timeout` (300), `wait` (false), `max_history` (10), `cleanup_on_fail` and `create_namespace` (true, main resource only).

## Constraints & gotchas
- The object's name comes from the manifest's `metadata.name`, else the instance name; names of 63 characters or more are replaced by a 20-character md5 hash.
- The namespace comes from the manifest's `metadata.namespace`, else the environment namespace; additional resources go into the same namespace.
- With `wait` false (the default) the apply succeeds even if the object never becomes ready.
- Changing the manifest's name or namespace deletes and recreates the object.
- The Helm utility modules are referenced without a pinned `ref`.

## Decisions
### Helm release settings live in the spec
- **Decision:** release settings are under `spec.helm_release` instead of the advanced section.
- **Why:** PR #440 (commit 7791aaa2) moved them from advanced to spec.
- **Applies to:** `spec.helm_release`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
