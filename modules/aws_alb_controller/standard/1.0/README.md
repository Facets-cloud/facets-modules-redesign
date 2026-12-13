# aws_alb_controller / standard 1.0

Deploys the AWS Load Balancer Controller on EKS clusters via Helm. This controller manages AWS Application Load Balancers (ALB) for Kubernetes Ingress and Network Load Balancers (NLB) for LoadBalancer Services. Includes IAM role with OIDC trust and the official AWS-recommended IAM policy.

- **Clouds:** aws

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `aws_iam_policy`
- `aws_iam_role`
- `aws_iam_role_policy_attachment`
- `helm_release`

Through modules:

- `github.com/Facets-cloud/facets-utility-modules//name?ref=3b222c02b481f2517be1a794a2b9b6184e140b19`

## Inputs

| Input | Type | Required |
|---|---|---|
| `cloud_account` | `@facets/aws_cloud_account` | yes |
| `eks_details` | `@facets/eks` | yes |
| `network_details` | `@facets/aws-vpc-details` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/aws-alb-controller` |

## Spec

Top-level fields: `controller_version`, `controller_replicas`, `tags`. The full schema is in `facets.yaml`.
