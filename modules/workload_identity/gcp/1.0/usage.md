# google_workload_identity / gcp

## Select when
- GKE pods need to call GCP APIs without keys: this creates (or reuses) a GCP service account, a Kubernetes ServiceAccount annotated with it, the `roles/iam.workloadIdentityUser` binding between them, and project-level role grants.
- For a service account without a Kubernetes binding, or with resource-level bindings, use `service_account/gcp`.

## Common overrides
- `spec.name`: base name for both accounts; `spec.gcp_sa_name` and `spec.k8s_sa_name` override each one.
- `spec.namespace`: where the Kubernetes ServiceAccount lives; empty uses the environment namespace.
- `spec.roles`: project-level roles for the GCP service account, e.g. `roles/storage.objectViewer`.
- `spec.use_existing_gcp_sa`: bind an existing GCP service account (named by `spec.gcp_sa_name` or `spec.name`) instead of creating one.
- `spec.use_existing_k8s_sa` with `spec.annotate_k8s_sa`: bind an existing Kubernetes ServiceAccount and annotate it with `kubectl`.

## Constraints & gotchas
- The cluster must have Workload Identity enabled (`<project>.svc.id.goog` pool).
- Without `spec.gcp_sa_name`, the GCP account ID is generated and capped at 30 characters.
- Roles are granted only at project level; resource-level bindings are not supported here.
- The annotation of an existing ServiceAccount runs once at create; later changes to it are not re-applied unless the triggers change.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
