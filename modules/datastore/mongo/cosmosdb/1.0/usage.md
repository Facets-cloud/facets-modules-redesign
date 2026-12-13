# mongo / cosmosdb

## Select when
- You need a MongoDB-API database on Azure as a managed service: an Azure Cosmos DB account (kind MongoDB) plus one database, in the network input's resource group and region.
- Pick `mongo/kubeblocks` for real MongoDB in AKS, `mongo/logical` for an existing shared database, or `mongo/aws-documentdb` on AWS.

## Common overrides
- `spec.sizing.max_throughput`: autoscale RU/s ceiling for the database (from 400).
- `spec.version_config.api_version` and `spec.version_config.consistency_level`: choose at creation; `session` is the default consistency.
- `spec.backup_config.enable_continuous_backup`: continuous backup (30-day point-in-time restore) instead of periodic (every 4 h, kept 7 days). Needed on any account you may later restore from.
- `spec.restore_config` (override-only): `spec.restore_config.restore_from_backup` with `spec.restore_config.source_account_name` and an RFC 3339 `spec.restore_config.restore_timestamp` creates a new account from a continuous-backup source.
- `spec.imports` (override-only): full Azure resource IDs in `spec.imports.account_name` and `spec.imports.database_name` adopt an existing account and database.

## Constraints & gotchas
- After creation the account ignores changes to API version, consistency, backup policy, locations and kind, and the database ignores throughput changes; edits to those spec fields do nothing.
- `spec.sizing.throughput_mode: serverless` only skips the database's autoscale throughput; the account is not created with the serverless capability.
- `spec.sizing.enable_multi_region` always adds East US as the secondary region.
- Public network access is enabled and there is no private endpoint; access is by keys only.
- Account and database have `prevent_destroy`: while the resource stays enabled, a change that replaces them fails the apply.
- Disabling or deleting the resource destroys the account and database with their data: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Back up the data and move consumers off first. Order: disable the consumers and the resource → release → verify → delete. A restore creates a new account in the source's region; it is not in place.
- Account names are generated within Azure's 44-character limit with a random suffix (none when importing).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
