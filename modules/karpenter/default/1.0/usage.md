# karpenter / default

## Select when
- An EKS cluster should scale nodes with Karpenter: the module creates the controller and node IAM roles, the node instance profile and EKS access entry, tags the private subnets and node security group for discovery, and installs the Karpenter chart in `kube-system`.
- NodePools and EC2NodeClasses are not created here; add them with a node pool module (for example `kubernetes_node_pool/aws`).

## Common overrides
- `spec.karpenter_version`: required, chart version from `oci://public.ecr.aws/karpenter` (default `1.5.0`); it must support the cluster's Kubernetes version.
- `spec.karpenter_replicas`: controller replicas; when unset the module uses 2, not the schema's 1.
- `spec.additional_node_policies`: extra policy ARNs for the node role (for example CloudWatch or X-Ray).
- `spec.tags`: extra tags on the IAM roles, instance profile and queue.

## Constraints & gotchas
- IAM names are `karpenter-controller-<cluster>` and `karpenter-node-<cluster>`, so only one instance per EKS cluster; a second fails with EntityAlreadyExists.
- Spot interruption handling (SQS queue and EventBridge rules) is off; it can only be turned on through an `interruption_handling` key that is not in the schema.
- Every private subnet of `inputs.network_details` and the cluster's node security group get the tag `karpenter.sh/discovery=<cluster>`; EC2NodeClasses should select on that tag.
- The controller may terminate only instances tagged `karpenter.sh/nodepool`.
- Controller resources are fixed (100m/256Mi requests, 1 CPU/1Gi limits).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
