# aws_alb_controller/standard/1.0

Deploys the AWS Load Balancer Controller on EKS clusters via Helm.
This controller manages AWS Application Load Balancers (ALB) for Kubernetes Ingress
and Network Load Balancers (NLB) for LoadBalancer Services.
Includes IAM role with OIDC trust and the official AWS-recommended IAM policy.

## Inputs

- `cloud_account`: @facets/aws_cloud_account
- `eks_details`: @facets/eks
- `network_details`: @facets/aws-vpc-details

## Outputs

- `default`: @facets/aws-alb-controller

_README added locally during clean-room onboarding run 2; the public catalog ships this module without one._
