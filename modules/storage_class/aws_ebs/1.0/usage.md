# storage_class / aws_ebs

## Select when
- An EKS cluster needs a Kubernetes StorageClass for EBS volumes through the EBS CSI driver (`ebs.csi.aws.com`), for example encrypted gp3 as the cluster default.
- For shared ReadWriteMany volumes use `storage_class/aws_efs` instead; EBS volumes attach to one node at a time.

## Common overrides
- `spec.volume_type`: `gp3` (default); `io1`/`io2` with `spec.iops` for I/O-heavy databases; `st1`/`sc1` for throughput or cold data.
- `spec.throughput` (gp3 only): MB/s, 125–1000.
- `spec.is_default`: only one StorageClass in a cluster should be default; set false when another class is.
- `spec.reclaim_policy`: `Retain` keeps the EBS volume after its claim is deleted.

## Constraints & gotchas
- The EBS CSI driver must be installed on the cluster (usually the EKS add-on).
- StorageClass parameters cannot be updated in place; changing type, IOPS, throughput or encryption recreates the class, and only new volumes get the new settings.
- `spec.name` is the cluster-wide class name; two resources with the same name conflict.
- With `WaitForFirstConsumer` (default) the volume is created in the zone of the pod's node.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
