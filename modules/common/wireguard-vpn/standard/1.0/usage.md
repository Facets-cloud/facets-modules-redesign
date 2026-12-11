# wireguard-vpn / standard

## Select when
- You want a WireGuard VPN server in a Kubernetes cluster, exposed through a public LoadBalancer, for engineers to reach private cluster or VPC addresses. It creates a `Wireguard` custom resource that the operator from `wireguard-operator/standard` (the `wireguard_operator` input) turns into a server.

## Common overrides
- `spec.namespace`: where the server runs; empty uses the environment namespace.
- `spec.enable_ip_forward`: keep on (default) so the server can route traffic to the cluster and VPC.

## Constraints & gotchas
- The wireguard-operator must be deployed first; without its CRDs the resource cannot be created.
- The service is always an internet-facing LoadBalancer (on AWS an external NLB with IP targets); there is no internal-only option.
- The MTU is set from the cluster's cloud: 1380 on GCP, 1500 elsewhere.
- Peers are not managed here: create `WireguardPeer` resources yourself; their configs land in the `<instance-name>-peer-configs` secret.
- Server pods get the `node_pool` input's node selector and taints as tolerations.

## Decisions
### MTU follows the cloud
- **Decision:** the MTU is derived from the cluster's cloud provider, not a spec field.
- **Why:** GCP requires 1380, while other clouds use 1500 (`main.tf` comment on `mtu`).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
