# network / azure_network

## Select when
- You need a new Azure VNet laid out for AKS: a resource group and a /16 VNet with one public /24 and one private /19 subnet per listed zone, a NAT gateway, and optional database subnets with private DNS zones for PostgreSQL and MySQL Flexible Servers.
- The subnet sizes are fixed. To use an existing VNet or a custom layout, pick another network flavor.

## Common overrides
- `spec.vnet_cidr` (override-only): required, a /16 per environment.
- `spec.region` and `spec.availability_zones`: one public and one private subnet is created per zone listed.
- `spec.nat_gateway.strategy`: `single` (default) or `per_az` for zone-redundant egress.
- `spec.database_config.enable_postgresql_flexible_subnet` and `spec.database_config.enable_mysql_flexible_subnet`: turn on before deploying `postgres/azure-flexible-server` or `mysql/azure-flexible-server`; each adds a delegated /24 subnet and its private DNS zone. `spec.database_config.enable_general_database_subnet` adds a /24 for private endpoints.
- `spec.tags`: extra tags on every resource.

## Constraints & gotchas
- Any CIDR other than a /16 fails validation.
- The resource group and VNet have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the resource group and VNet: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Remove everything deployed into the network first. Order: disable the consumers and the resource → release → verify → delete.
- Changing `spec.vnet_cidr` or the zone list recomputes the subnet CIDRs and recreates subnets, which destroys everything placed in them. Database subnets keep fixed CIDRs whether enabled or not.
- A delegated database subnet can host only its own Flexible Server type.
- The default NSG allows all traffic within the VNet; database subnets get their own NSG with VNet inbound and storage, Azure AD and Monitor outbound rules.
- The general database subnet routes through the first zone's NAT route table, also with `per_az`.

## Decisions
### Database subnet CIDRs are always reserved
- **Decision:** space for all three database subnets is allocated whether or not they are enabled.
- **Why:** so each subnet type keeps the same CIDR and enabling or disabling one never reassigns the others (`locals.tf` comment above `all_subnet_cidrs_with_database`).
- **Applies to:** `spec.database_config`

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
