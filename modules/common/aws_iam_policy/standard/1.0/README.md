# aws_iam_policy / standard 1.0

Adds AWS IAM Policy

- **Clouds:** aws

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `aws_iam_policy`

Through modules:

- `github.com/Facets-cloud/facets-utility-modules//name`

## Inputs

| Input | Type | Required |
|---|---|---|
| `cloud_account` | `@facets/aws_cloud_account` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/iam_policy` |

## Spec

Top-level fields: `aws_iam_policy`, `name`, `policy`. The full schema is in `facets.yaml`.
