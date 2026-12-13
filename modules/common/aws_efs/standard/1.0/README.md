# aws_efs / standard 1.0

Creates an AWS EFS (Elastic File System) with mount targets in all private subnets and a dedicated security group allowing NFS access from within the VPC. Provides generic shared file storage usable by Kubernetes, Lambda, ECS, or any service.

- **Clouds:** aws

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `aws_efs_file_system`
- `aws_efs_file_system_policy`
- `aws_efs_mount_target`
- `aws_security_group`

Through modules:

- `github.com/Facets-cloud/facets-utility-modules//name`

## Inputs

| Input | Type | Required |
|---|---|---|
| `cloud_account` | `@facets/aws_cloud_account` | yes |
| `network_details` | `@facets/aws-vpc-details` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/aws_efs` |

## Spec

Top-level fields: `encrypted`, `enforce_tls`, `performance_mode`, `throughput_mode`, `provisioned_throughput_in_mibps`, `kms_key_id`, `availability_zone_name`, `lifecycle_policy`, `tags`. The full schema is in `facets.yaml`.
