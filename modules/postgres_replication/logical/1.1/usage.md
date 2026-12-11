# postgres_replication / logical

## Select when
- You migrate PostgreSQL databases live from a source instance (typically AWS RDS) to a target (typically GCP Cloud SQL) with logical replication, keeping the source writable until cutover.
- The apply installs only RBAC, credential Secrets, a scripts ConfigMap and suspended CronJobs in the cluster from the `kubernetes_details` input; each database advances PREFLIGHT → PUBLISH → SCHEMA → LOAD → INDEX → STEADY when you run Kubernetes actions (`run`, `cutover`, `finalize-cutover`, `verify-parity`, `status` and others).
- For a one-time offline copy without replication, use a dump/restore module (`mysql_dump_restore`, `mongo_dump_restore`, `redis_dump_restore`) instead.

## Common overrides
- `spec.source` and `spec.target`: host, port, admin and replication users, with passwords as blueprint secret references.
- `spec.databases`: one entry per database with `source_db`, `target_db`, `publication` and `subscription`, plus optional schema, table, extension and foreign-key exclusions.
- `spec.options.allow_mutation`: false pre-stages the resource so only read-only actions (`preflight`, `discover-roles`, `verify-parity`, `verify-lag`, `status`) can run; flip to true to migrate.
- `spec.target.login_roles`: target login roles to create (run `discover-roles` first). Passwords are generated and exposed in the sensitive `target_login_role_passwords` output; `spec.options.target_login_role_mode` controls whether existing roles' passwords are rotated.
- `spec.options.max_concurrent_databases` and `spec.options.load_ready_timeout_seconds`: tune for large migrations.

## Constraints & gotchas
- The source needs `wal_level = logical` with free replication slots and WAL senders (preflight reports them), and every published table needs a primary key or replica identity, or preflight fails.
- The runner refuses when source and target hosts are the same.
- Only one mutating action runs at a time, enforced by a lock in the `<name>-state` ConfigMap; re-running `run` resumes from the last completed phase.
- SCHEMA refuses a non-empty target public schema unless `spec.options.allow_schema_reset` is true, which drops and recreates it.
- Cutover is two steps: `cutover` syncs sequences and disables the subscription without dropping it; `finalize-cutover` drops it and cleans the source slot. Until then the source slot retains WAL, so watch `verify-lag`.
- `spec.target.repl_user` and `spec.target.repl_password` are reserved and not used yet.
- The `verify-lag` and `poller` CronJobs run on a schedule; the others run only through actions.

## Decisions
### Runner credentials live in Secrets, not CronJob specs
- **Decision:** source, target and Slack credentials go into Secrets read through `secretKeyRef`.
- **Why:** commit f0eabbca (#455) "keep runner credentials out of CronJob specs", so they do not appear in the CronJob manifests.
- **Applies to:** `spec.source.admin_password`, `spec.source.repl_password`, `spec.target.admin_password`, `spec.slack.token_secret`

## Changelog
### 1.1 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
