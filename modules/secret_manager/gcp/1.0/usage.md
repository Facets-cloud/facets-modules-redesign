# secret_manager / gcp

## Select when
- You want Facets project secrets and variables mirrored into GCP Secret Manager so workloads read them from GCP: one GCP secret per entry, with a single shared replication, label, expiry and rotation policy.

## Common overrides
- `spec.secrets` and `spec.variables`: map of GCP secret name to a Facets secret or variable reference. On a name clash `spec.secrets` wins.
- `spec.replication.type`: `auto` (default, optional CMEK via `spec.replication.kms_key_name`) or `user_managed` with regions in `spec.replication.replicas`.
- `spec.rotation` with `spec.topics`: rotation notifications to Pub/Sub; rotation requires at least one topic.
- `spec.expire_time` or `spec.ttl`: set at most one.

## Constraints & gotchas
- Only the first version is written. Later changes to the Facets secret or variable are not pushed (`ignore_changes` on the value); update versions in GCP yourself.
- An entry that resolves to an empty value is stored as `PLACEHOLDER_NOT_SET`.
- Replication cannot be changed after secrets are created.
- Removing an entry or the resource deletes the GCP secret with all its versions; there is no `prevent_destroy`.
- Read access for workloads is not granted here.

## Decisions
### Values are seeded once, never overwritten
- **Decision:** the secret version is created once and its value is ignored afterwards.
- **Why:** so a deploy never overwrites a value updated in GCP; all later updates are made in GCP Console or gcloud (`secret_version.tf` comments).
- **Applies to:** `spec.secrets`, `spec.variables`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
