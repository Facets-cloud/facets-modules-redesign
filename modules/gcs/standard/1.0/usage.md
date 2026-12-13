# gcs / standard

## Select when
- An application needs a Google Cloud Storage bucket with versioning, an optional lifecycle rule, CMEK and public access prevention. Consumers get read-only and read-write role names plus an IAM condition scoped to the bucket.
- For landing-zone audit log storage use `gcp_log_sink/standard`.

## Common overrides
- `spec.storage_class`, `spec.versioning_enabled`, `spec.uniform_bucket_level_access`: required.
- `spec.location`: per environment (override-only); empty uses the cloud account's region, then the environment region.
- `spec.public_access_prevention`: set `enforced` for buckets that must never be public.
- `spec.force_destroy`: default true. Set false for buckets with data you cannot lose.
- `spec.lifecycle_rules`: one rule that deletes objects or moves them to another class after `age_days`.
- `spec.kms_key_name`: full crypto key ID for CMEK.

## Constraints & gotchas
- With `spec.force_destroy` true (the default), removing the resource deletes the bucket and every object in it.
- The bucket name is `<env unique name>-<instance name>`, lowercased; names over 63 characters are truncated with a random suffix. Renaming the resource or changing `spec.location` replaces the bucket.
- `inputs.cloud_account` is marked optional, but the bucket's project comes from it, so the plan fails without it.
- With `spec.kms_key_name`, the project's GCS service agent needs `roles/cloudkms.cryptoKeyEncrypterDecrypter` on the key (`gcp_kms/standard` with `service_agents: [storage]`).
- Only one lifecycle rule is supported.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
