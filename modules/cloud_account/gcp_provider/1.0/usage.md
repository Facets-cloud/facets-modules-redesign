# cloud_account / gcp_provider

## Select when
- Modules in a GCP environment need `google` and `google-beta` providers (>= 6.43.0) scoped to the project of a cloud account already linked in the Facets control plane. Wire its output to every module's `cloud_account` input.
- For org-level resources (folders, projects, org policies) use `cloud_account/gcp_org_provider`.

## Common overrides
- `spec.cloud_account`: required, per environment (override-only).
- `spec.region`: required, per environment (override-only); downstream modules read it as `region`.

## Constraints & gotchas
- Credentials are read at plan time by the CP's `secret-fetcher.py` (`/sources/primary/capillary-cloud-tf`), so the module only plans inside a Facets release, not locally.
- The linked account may hold a service account key, a workload identity federation config, or an impersonation marker. With the marker the provider uses the release pod's own identity and impersonates the account's service account, so that identity needs `roles/iam.serviceAccountTokenCreator` on it, and `credentials` in the output is null.
- `project` and `project_id` carry the same value; `project` is kept for older consumers.

## Decisions
### Impersonated accounts use the release pod's identity
- **Decision:** for impersonation-linked accounts the output sets `impersonate_service_account` and no credentials.
- **Why:** such accounts have no stored source credential (PR #437, commit 15f86250).
- **Applies to:** `spec.cloud_account`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
