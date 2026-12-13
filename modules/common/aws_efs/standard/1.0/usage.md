# aws_efs / standard

## Select when
- Workloads in an AWS VPC need a shared NFS file system (EFS): Kubernetes pods through the EFS CSI driver, Lambda, ECS or EC2. The module creates the file system, a mount target in every private subnet and an NFS security group open to the VPC CIDR.
- To use it from Kubernetes, also add `aws_efs_csi_driver/standard` and a `storage_class/aws_efs` that points at this file system. For single-pod block storage use EBS (`storage_class/aws_ebs`).

## Common overrides
- `spec.throughput_mode`: `bursting` (default), `elastic` for spiky workloads, or `provisioned` together with `spec.provisioned_throughput_in_mibps`.
- `spec.lifecycle_policy.transition_to_ia`: move cold files to Infrequent Access (e.g. `AFTER_30_DAYS`); `transition_to_primary_storage_class: AFTER_1_ACCESS` moves them back when read.
- `spec.enforce_tls`: attach a file system policy that denies non-TLS NFS. Every client must mount with TLS (the EFS CSI driver does by default).
- `spec.kms_key_id`: a customer-managed KMS key ARN; empty uses the AWS-managed EFS key.

## Constraints & gotchas
- The file system has `prevent_destroy`: while the resource stays enabled, a change that replaces the file system fails the apply.
- Disabling or deleting the resource destroys the file system and every file on it: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Back up the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete. Changing `spec.encrypted`, `spec.kms_key_id`, `spec.performance_mode` or `spec.availability_zone_name` replaces it, so those must be right on the first apply.
- `spec.availability_zone_name` makes it a One Zone file system, but mount targets are still created in every private subnet; subnets outside that zone fail.
- NFS (2049/TCP) is allowed only from the VPC CIDR in `inputs.network_details`; clients in peered VPCs or on-premises cannot mount.
- With `spec.enforce_tls` on, NFS access through anything other than a mount target is also denied.

## Decisions
### Enforcing TLS is opt-in
- **Decision:** the deny-non-TLS file system policy is created only when `spec.enforce_tls` is true.
- **Why:** existing clients that mount without TLS would lose access when the policy appears (commit 978c22ef, PR #462).
- **Applies to:** `spec.enforce_tls`

### The file system is separate from the Kubernetes storage class
- **Decision:** this module only creates EFS; the CSI driver and the StorageClass are separate modules.
- **Why:** so the same file system can serve Kubernetes, Lambda, ECS or EC2 (commit e298fc54).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
