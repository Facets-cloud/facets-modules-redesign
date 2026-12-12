# redis / azure_cache_custom

## Select when
- You need managed Redis on Azure: Azure Cache for Redis with TLS 1.2 only. Premium adds VNet injection into the network's database (or private) subnet, a firewall rule for those subnets, clustering, replicas and RDB backups to a storage account the module creates.
- Pick `redis/kubeblocks` to run Redis in AKS, or `redis/logical` to reuse an existing cache.

## Common overrides
- `spec.sizing.sku_name`, `spec.version_config.family` and `spec.sizing.capacity`: `Premium` with family `P` (default) for production; `Basic`/`Standard` use family `C` and have public access only.
- `spec.sizing.shard_count` and `spec.sizing.replicas_per_primary`: Premium clustering and replicas.
- `spec.imports` (override-only): `spec.imports.import_existing` with `spec.imports.cache_resource_id` (and `spec.imports.firewall_rule_resource_id`) adopts an existing cache; only its configuration is imported, not its data.

## Constraints & gotchas
- After creation the cache ignores changes to SKU, family, capacity, version, shard count, Redis configuration, subnet and TLS settings; editing those spec fields does nothing.
- There is no restore at creation. Importing data from an RDB file is a manual step in the Azure portal (Import Data) and only works on Premium.
- Cache and backup storage account have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the cache, the backup storage account and its backups: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Export the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete. The storage account name has a timestamp suffix and must fit 24 characters, checked by a precondition.
- When importing, no backup storage is created and backups are not configured.
- The non-TLS port is disabled; clients connect on 6380 with the primary access key.

## Decisions
### No restore from backup at creation
- **Decision:** the module exposes no restore option; data import is a manual portal step after creation.
- **Why:** Azure Cache for Redis does not support restoring from an RDB file at Terraform creation time, unlike the MySQL/PostgreSQL Flexible Servers (`main.tf` comment block "Data Import/Restore Instructions").

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
