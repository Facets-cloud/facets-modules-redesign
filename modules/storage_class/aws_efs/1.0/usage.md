# storage_class / aws_efs

## Select when
- Pods need shared ReadWriteMany volumes on EKS: this creates a StorageClass that dynamically provisions an EFS access point per claim on the file system from the `aws_efs` input, through the EFS CSI driver from the `csi_driver` input.
- For single-node block volumes use `storage_class/aws_ebs` instead.

## Common overrides
- `spec.name`: the cluster-wide class name; empty uses the resource name.
- `spec.reclaim_policy`: `Retain` keeps the access point and its data after the claim is deleted.
- `spec.directory_permissions`: POSIX mode of each access point's root directory (default `700`).

## Constraints & gotchas
- The class is never the cluster default.
- Mounts always use TLS and IAM authorization, so the pods' role (or the node role) needs EFS client permissions.
- The EFS file system needs mount targets in the cluster's subnets with NFS (2049) allowed from the nodes.
- StorageClass parameters cannot be updated in place; changes recreate the class and affect only new volumes.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
