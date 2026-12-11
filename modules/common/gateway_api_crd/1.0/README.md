# gateway_api_crd / default 1.0

Installs Kubernetes Gateway API CRDs for use with Gateway implementations like NGINX Gateway Fabric

- **Clouds:** aws, azure, gcp, kubernetes

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `kubernetes_cluster_role_binding_v1`
- `kubernetes_cluster_role_v1`
- `kubernetes_job_v1`
- `kubernetes_service_account_v1`

## Inputs

| Input | Type | Required |
|---|---|---|
| `kubernetes_details` | `@facets/kubernetes-details` | yes |
| `kubernetes_node_pool_details` | `@facets/kubernetes_nodepool` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/gateway_api_crd` |

## Spec

Top-level fields: `channel`, `version`. The full schema is in `facets.yaml`.
