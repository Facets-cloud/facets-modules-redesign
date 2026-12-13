# monitoring / mongo

## Select when
- A MongoDB resource (any flavor exposing `@facets/mongo`, typically `mongo/kubeblocks`) should be scraped and alerted on by the Prometheus Operator stack from `prometheus/k8s_standard`.
- It installs the `prometheus-mongodb-exporter` Helm chart with a ServiceMonitor, a PrometheusRule with 7 alerts, and a Grafana dashboard ConfigMap.
- Managed cloud Mongo services usually come with their own cloud monitoring; use this when the database is reachable from the cluster and you want it in your own Prometheus.

## Common overrides
- `spec.resources`: raise `spec.resources.limits.memory` for large replica sets with many collections; the defaults are 100m/128Mi requests and 200m/256Mi limits.
- `spec.additional_helm_values`: deep-merged into the exporter chart values for anything not modeled (extra exporter flags, pod annotations).

## Constraints & gotchas
- Metrics and alerts are always on, and the alert thresholds are fixed in `locals.tf` (connections > 80 %, resident memory > 3 GB, replication lag > 10 s, queued operations > 100, slow queries > 10/s, plus down and unhealthy-member alerts). They are not spec fields.
- The ServiceMonitor and PrometheusRule carry the `release` label from the Prometheus input; a Prometheus whose selectors use another label will not pick them up.
- The exporter connects as the Mongo input's writer user to the writer host on the `admin` database, and is deployed in the namespace parsed from that host (`service.namespace.svc...`), falling back to the environment namespace.
- With the `node_pool` input set, the exporter gets that pool's node selector and tolerations.

## Decisions
### The exporter connects through the primary service
- **Decision:** the exporter URI points at the writer (primary) service host, not at individual replica set members.
- **Why:** connecting to the service avoids a DNS mismatch, and the exporter still collects replica set metrics through it (`locals.tf` comment on the exporter URI).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
