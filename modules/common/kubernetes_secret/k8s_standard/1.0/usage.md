# kubernetes_secret / k8s_standard

## Select when
- Workloads need an Opaque Kubernetes Secret of key-value pairs in the environment namespace.
- For non-secret settings use `config_map/k8s_standard`; for AWS Secrets Manager `aws_secret_manager/standard`.

## Common overrides
- `spec.data`: entries keyed by a label, each with `key` (the secret key) and `value`. Use secret references for the values.

## Constraints & gotchas
- The secret is named after the lowercased instance name in the environment namespace; there is no namespace override.
- Values are stored in Terraform state.
- Two entries with the same `key` collapse into one.
- Pods do not see changes until they restart; roll them on the output's `hash`.

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
