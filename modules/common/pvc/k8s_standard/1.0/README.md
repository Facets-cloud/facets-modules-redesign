# pvc / k8s_standard

Create and manage Kubernetes Persistent Volume Claims for stateful workloads

- **Intent / flavor / version:** `pvc` / `k8s_standard` / `1.0`
- **Clouds:** aws, azure, gcp, kubernetes
- **Inputs:** `kubernetes_details` (@facets/kubernetes-details)
- **Outputs:** `default` (@facets/pvc)

## What it creates

- Module `name`
- Module `pvc`

## Usage

When to select this module, the overrides that matter, constraints and decisions are in [usage.md](usage.md).
