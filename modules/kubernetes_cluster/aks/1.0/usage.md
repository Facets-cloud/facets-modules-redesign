# kubernetes_cluster / aks

## Select when
- An Azure environment needs a managed AKS cluster in the VNet from `network/azure_network`, with Azure CNI, Calico network policy, workload identity, Entra ID RBAC and auto-upgrade. Add workload node pools with `kubernetes_node_pool/azure`.

## Common overrides
- `spec.cluster.sku_tier`: `Free` (default, no API uptime SLA) or `Standard` for production.
- `spec.cluster.cluster_endpoint_public_access_cidrs`: per environment (override-only); restrict API access (default `0.0.0.0/0`).
- `spec.node_pools.system_np`: system pool size (`node_count`, `instance_type`, `max_pods`, `os_disk_size_gb`, `enable_auto_scaling`).
- `spec.auto_upgrade_settings`: `automatic_channel_upgrade` (default `stable`), `max_surge`, and the `maintenance_window` (frequency, day, hours UTC).

## Constraints & gotchas
- The Kubernetes version is not set (`null`): AKS picks the default at creation and the upgrade channel moves it after that.
- The system pool runs only critical add-ons (`only_critical_addons_enabled`); workloads need a separate node pool.
- With autoscaling on, the system pool scales between `node_count` and a fixed maximum of 10.
- Nodes go into the first private subnet of `inputs.network_details`; the service CIDR is fixed at `172.16.0.0/20`, which must not overlap the VNet.
- The cluster is not private; the API server is public, limited only by the allowed CIDRs.
- The maintenance window length is `end_time - start_time` hours; an end before the start fails.
- The node resource group is `MC_<cluster name>`.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
