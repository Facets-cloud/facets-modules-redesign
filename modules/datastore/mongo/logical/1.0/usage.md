# mongo / logical

## Select when
- Several services should share one already provisioned Mongo or DocumentDB datastore: this flavor re-exposes the selected datastore's `@facets/mongo` outputs, optionally pointed at a logical database. It creates no cloud resources and needs no provider.
- To create the datastore itself, use a real flavor (`mongo/kubeblocks`, `mongo/aws-documentdb`, `mongo/cosmosdb`, `mongo/ovh`).

## Common overrides
- `spec.source`: the existing mongo resource to re-expose. Override it per environment to point each environment at its own shared cluster.
- `spec.database_name`: set to target a logical database; it replaces the `/<db>` segment of the connection strings and keeps the `?…` parameters (tls, replicaSet). Empty passes the source through as is.

## Constraints & gotchas
- The database is not created and no user or permission is added; the consumer uses the source's credentials and Mongo creates the database on first write.
- Fields missing on the source come through as null.
- Changes to the source (credential rotation, endpoint change) flow through on the next release of this resource and its consumers.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
