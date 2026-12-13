# storage_class / aws_efs

Creates a Kubernetes StorageClass backed by the AWS EFS CSI driver for dynamic provisioning of shared EFS-backed persistent volumes. Requires the aws_efs_csi_driver module to be deployed on the cluster first.

- **Intent / flavor / version:** `storage_class` / `aws_efs` / `1.0`
- **Clouds:** aws
- **Inputs:** `kubernetes_cluster` (@facets/eks), `csi_driver` (@facets/aws-efs-csi-driver), `aws_efs` (@facets/aws_efs)
- **Outputs:** `default` (@facets/storage-class)

## What it creates

- `kubernetes_storage_class_v1`

## Usage

When to select this module, the overrides that matter, constraints and decisions are in [usage.md](usage.md).
