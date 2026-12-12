# k8s_callback / k8s_standard 1.1

Creates ServiceAccount with admin role and registers OVH K8s credentials with Facets control plane

- **Clouds:** aws, azure, gcp, kubernetes

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `kubernetes_cluster_role_binding`
- `kubernetes_secret`
- `kubernetes_service_account`
- `null_resource`

Reads: `kubernetes_secret`.

## Inputs

| Input | Type | Required |
|---|---|---|
| `kubernetes_details` | `@facets/kubernetes-details` | yes |
