# wireguard-operator / standard

## Select when
- You want WireGuard VPN servers in a Kubernetes cluster: this installs the nccloud wireguard-operator (chart 0.2.0) and its `Wireguard` and `WireguardPeer` CRDs. Deploy it once, then add `wireguard-vpn/standard` resources that take its output.

## Common overrides
- `spec.namespace`: where the operator runs; empty uses the environment namespace.
- `spec.operator_resources`: controller CPU and memory requests and limits.
- `spec.values`: extra chart values, applied after the module's.

## Constraints & gotchas
- The chart version is fixed in the module; `spec.values` cannot change it.
- The release uses `fullnameOverride: wireguard-operator`, so only one operator release fits per namespace.
- The release is atomic with a 10-minute timeout; a failed install rolls back.
- The operator manages network configuration and needs elevated permissions.
- Pods get the `node_pool` input's node selector and taints as tolerations.

## Decisions
### Fixed fullname for the operator
- **Decision:** the chart's `fullnameOverride` is `wireguard-operator`.
- **Why:** to prevent errors from names longer than 63 characters (`main.tf` comment "Naming (prevents 63-char errors)").

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
