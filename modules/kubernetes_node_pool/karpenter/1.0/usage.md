# kubernetes_node_pool / karpenter

## Select when
- An EKS Standard cluster with Karpenter (`karpenter/default`) needs a NodePool and EC2NodeClass: instance families and sizes, Spot or on-demand, labels, taints and resource caps.
- For EKS Auto Mode use `kubernetes_node_pool/eks_automode`.

## Common overrides
- `spec.instance_families` (default `t3`, `t3a`) and `spec.instance_sizes` (default `medium`, `large`, `xlarge`): instance types are every combination of the two.
- `spec.capacity_types` (default on-demand and Spot) and `spec.architecture`.
- `spec.cpu_limits` / `spec.memory_limits`: caps across all nodes of the pool.
- `spec.labels`, `spec.taints`, `spec.tags`.
- `spec.enable_consolidation`: default true (`WhenEmptyOrUnderutilized` after 1m); false only removes empty nodes.

## Constraints & gotchas
- Nodes run Amazon Linux 2023 with `al2023@latest`, so a new AMI rolls nodes as they are replaced.
- Nodes expire after 720 hours (30 days) and are replaced.
- Subnets and security groups are found by the tag `karpenter.sh/discovery=<cluster>`, which `karpenter/default` sets.
- Every combination of family and size must exist in EC2; invalid ones are simply never launched.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
