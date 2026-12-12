# k8s_access_controls / k8s_standard 1.0

Creates Kubernetes RBAC Roles and ClusterRoles for access control. Includes default read and debug roles for Facets platform integration.

- **Clouds:** aws, azure, gcp, kubernetes

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `kubernetes_cluster_role_v1`
- `kubernetes_role_v1`

## Inputs

| Input | Type | Required |
|---|---|---|
| `kubernetes_details` | `@facets/kubernetes-details` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/k8s_access_controls` |

## Spec

Top-level fields: `roles`, `cluster_roles`. The full schema is in `facets.yaml`.
