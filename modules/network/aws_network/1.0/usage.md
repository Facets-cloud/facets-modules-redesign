# network / aws_network

## Select when
- You need a new AWS VPC laid out for EKS: a /16 split into one private /19, one public /24 and one database /24 per availability zone, with NAT, an internet gateway, a DB subnet group and optional VPC endpoints.
- The subnet sizes are fixed. To use an existing VPC or a custom layout, pick another network flavor or adopt the VPC elsewhere.

## Common overrides
- `spec.vpc_cidr` (override-only): required, a /16 per environment. Give each environment a different block if VPCs may ever be peered.
- `spec.nat_gateway.strategy`: `single` (default, cheaper, one AZ is a single point of failure for egress) or `per_az` for production.
- `spec.auto_select_azs` and `spec.availability_zones`: the default uses the region's first 3 AZs; set false and list 2–5 AZs to pin them.
- `spec.vpc_endpoints`: S3 and DynamoDB gateway endpoints are free; each interface endpoint is billed per AZ, so enable only the ones you need.
- `spec.tags`: extra string tags on every resource; `Name` and `Environment` are reserved.

## Constraints & gotchas
- Any CIDR other than a /16 fails validation.
- Changing `spec.vpc_cidr`, the AZ list or their order recreates subnets, which destroys everything placed in them.
- Database subnets have no route to the internet.
- Public and private subnets carry the EKS load balancer role tags; the private subnets' `karpenter.sh/discovery` tag is left to the cluster module (`ignore_changes`).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
