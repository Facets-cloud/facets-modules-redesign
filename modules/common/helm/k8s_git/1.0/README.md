# helm / k8s_git 1.0

Deploy a Helm chart from a Git repository using sparse checkout

- **Clouds:** aws, azure, gcp, kubernetes

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `helm_release`

Through modules:

- `github.com/Facets-cloud/facets-utility-modules//name`

Reads: `external`.

## Inputs

| Input | Type | Required |
|---|---|---|
| `kubernetes_details` | `@facets/kubernetes-details` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/helm` |

## Spec

Top-level fields: `git_owner`, `git_repository`, `git_base_url`, `git_ref`, `chart_path`, `git_username`, `git_token`, `release_name`, `namespace`, `values`, `wait_config`. The full schema is in `facets.yaml`.
