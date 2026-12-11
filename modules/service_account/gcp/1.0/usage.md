# service_account / gcp

## Select when
- You need a standalone GCP service account with IAM role bindings on the project or on specific resources (buckets, BigQuery datasets, Pub/Sub topics and subscriptions, secrets, KMS keys and key rings, Artifact Registry repositories, Cloud Run services and jobs, Cloud Tasks queues).
- For a Kubernetes pod identity on GKE, use `google_workload_identity/gcp` instead, which also binds a Kubernetes ServiceAccount.

## Common overrides
- `spec.iam_bindings`: one entry per binding with `resource_type`, `role` and, for non-project types, `resource_name`. Cloud Run and Cloud Tasks bindings take a `location`; empty uses the cloud account's region.
- `spec.display_name` and `spec.description`: labels shown in the console.
- `spec.create_key`: creates a JSON key exposed as the sensitive `private_key` attribute. Prefer workload identity; use keys only when nothing else works.

## Constraints & gotchas
- The account ID is generated from the environment and resource name, lowercased and capped at 30 characters; renaming the resource replaces the account and its bindings.
- Bindings are additive (`*_iam_member`); they never remove other members of a role.
- The target resources must exist and be in the cloud account's project unless `resource_name` is a full resource path.
- A created key is stored in Terraform state.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
