# aws_alb_controller / standard

## Select when
- An EKS cluster needs the AWS Load Balancer Controller so Kubernetes Ingresses get ALBs and `LoadBalancer` Services get NLBs. The module creates the IRSA role and policy and installs the `aws-load-balancer-controller` chart in `kube-system`.
- For NGINX-based ingress use the `ingress` modules.

## Common overrides
- `spec.controller_version`: chart version from `https://aws.github.io/eks-charts` (default `3.0.0`). The IAM policy is the official v3.0.0 policy, so check the upstream policy before moving to a release that needs new permissions.
- `spec.controller_replicas`: default 1; set 2 for production so ALB reconciliation survives a node drain.
- `spec.tags`: extra tags for the controller's IAM role and policy.

## Constraints & gotchas
- The controller pods have `nodeSelector: node-role=system` and no tolerations. A cluster without nodes labelled `node-role=system` leaves them Pending and the Helm wait (600s) fails.
- `spec.tags` and the environment tags go on the IAM role and policy only; they are not passed to the chart, so the ALBs and NLBs the controller creates do not get them.
- The release name is fixed (`aws-load-balancer-controller` in `kube-system`), so only one instance per cluster can exist; an existing install of the same name blocks the apply.
- The chart is installed into the VPC from `inputs.network_details` and the region from `inputs.cloud_account`; wiring a different VPC than the cluster's makes target registration fail.

## Decisions
### Use the official upstream IAM policy
- **Decision:** the controller role gets the official v3.0.0 policy from kubernetes-sigs/aws-load-balancer-controller, not a reduced one.
- **Why:** the earlier simplified policy caused AccessDenied on `DescribeListenerAttributes` with chart v3.0.0 (commit 008d76e5).
- **Applies to:** `spec.controller_version`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
