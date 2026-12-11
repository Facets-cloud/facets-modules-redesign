# config_map / k8s_standard

## Select when
- Workloads need a Kubernetes ConfigMap of non-secret key-value settings in the environment namespace.
- For credentials use `kubernetes_secret/k8s_standard`.

## Common overrides
- `spec.data`: entries keyed by a label; each has `key` (the ConfigMap key) and `value` (always a string).

## Constraints & gotchas
- The ConfigMap is named after the lowercased instance name in the environment namespace; there is no namespace override.
- Two entries with the same `key` collapse into one; the last wins.
- Pods do not see changes until they restart; roll them on the output's `hash`, which changes whenever `spec.data` changes.

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
