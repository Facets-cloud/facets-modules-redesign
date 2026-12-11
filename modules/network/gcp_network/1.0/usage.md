# network / gcp_network

## Select when
- You need a new GCP VPC laid out for GKE: a /16 split into regional private (/19, with GKE pod and service secondary ranges), public, database and proxy-only internal-LB subnets, a private services connection for Cloud SQL and Memorystore, and Cloud NAT.
- The subnet sizes are fixed. To use an existing VPC or a custom layout, pick another network flavor.

## Common overrides
- `spec.vpc_cidr` (override-only): a /16 per environment (default 10.0.0.0/16). Give each environment a different block if VPCs may ever be peered.
- `spec.firewall_rules`: SSH (to instances tagged `ssh-access`) and HTTPS (`https-server`) are open to the internet by default; turn off `spec.firewall_rules.allow_ssh` or narrow `spec.firewall_rules.ssh_source_ranges` for production. HTTP (`http-server`) is off.
- `spec.vpc_connector.enabled`: adds a Serverless VPC Access connector for Cloud Run, Cloud Functions and App Engine.
- `spec.enable_flow_logs`: VPC flow logs on all subnets except the internal-LB one; adds logging cost.
- `spec.labels`: extra string labels on every resource; reserved keys are rejected.

## Constraints & gotchas
- Any CIDR other than a /16 fails validation.
- Subnets are regional; `spec.zones` and `spec.auto_select_zones` only fill the `zones` output for downstream modules.
- Changing `spec.vpc_cidr` recreates the subnets, which destroys everything placed in them.
- The private subnet's secondary ranges are in `ignore_changes`, so GKE-added ranges are not removed.
- The private services connection reserves a /20 of the VPC for Google-managed services.

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
