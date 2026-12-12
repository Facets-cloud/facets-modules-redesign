# gcs / standard 1.0

Creates and manages a Google Cloud Storage bucket with configurable options.

- **Clouds:** gcp

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `google_storage_bucket`
- `random_id`

## Inputs

| Input | Type | Required |
|---|---|---|
| `cloud_account` | `@facets/gcp_cloud_account` | no |

## Outputs

| Output | Type |
|---|---|
| `attributes.bucket_iam_condition_expression` | `@outputs/gcp_iam_condition_expression` |
| `attributes.read_only_role` | `@outputs/gcp_iam_role_name` |
| `attributes.read_write_role` | `@outputs/gcp_iam_role_name` |
| `default` | `@outputs/google_cloud_storage_bucket` |

## Spec

Top-level fields: `storage_class`, `versioning_enabled`, `uniform_bucket_level_access`, `requester_pays`, `location`, `lifecycle_rules`, `custom_labels`, `public_access_prevention`, `kms_key_name`, `force_destroy`. The full schema is in `facets.yaml`.
