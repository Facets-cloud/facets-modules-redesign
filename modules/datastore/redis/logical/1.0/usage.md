# redis / logical

## Select when
- Several services should share one already provisioned Redis (for example, staging consolidation): this flavor re-exposes the selected datastore's `@facets/redis` outputs, optionally on another logical database index. It creates no cloud resources and needs no provider.
- To create the cache itself, use a real flavor (`redis/aws-elasticache`, `redis/gcp-memorystore`, `redis/azure_cache_custom`, `redis/kubeblocks`).

## Common overrides
- `spec.source`: the existing redis resource to re-expose. Override it per environment to point each environment at its own shared cache.
- `spec.db_index`: a distinct index per consumer keeps their keys apart; 0 (default) passes the source through unchanged.

## Constraints & gotchas
- Logical database indexes do not exist in Redis Cluster mode (only index 0), so `spec.db_index` is ignored by cluster-mode clients.
- All consumers share the source's memory, eviction policy and credentials; one noisy consumer can evict another's keys.
- Changes to the source flow through on the next release of this resource and its consumers.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
