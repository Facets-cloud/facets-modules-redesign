# aws_secret_manager / standard 1.0

AWS Secrets Manager - Standard

- **Clouds:** aws

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `aws_secretsmanager_secret`
- `aws_secretsmanager_secret_policy`
- `aws_secretsmanager_secret_rotation`
- `aws_secretsmanager_secret_version`
- `random_string`

Through modules:

- `github.com/Facets-cloud/facets-utility-modules//name`

## Inputs

| Input | Type | Required |
|---|---|---|
| `cloud_account` | `@facets/aws_cloud_account` | no |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/aws_secret_manager` |

## Spec

Top-level fields: `override_default_name`, `override_name`, `description`, `kms_key_id`, `policy`, `recovery_window_in_days`, `rotation`, `secrets`. The full schema is in `facets.yaml`.
