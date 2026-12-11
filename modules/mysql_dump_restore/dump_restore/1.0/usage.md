# mysql_dump_restore / dump_restore

## Select when
- You migrate MySQL databases one time from a source to a target with `mysqldump --single-transaction` piped into `mysql`, run from inside a Kubernetes cluster that can reach both.
- The apply installs only suspended CronJobs, a state ConfigMap and six Kubernetes actions (`preflight-checks-k8s`, `dump-restore-k8s`, `reset-target-db-k8s`, `verify-restore-k8s`, `show-status-k8s`, `debug-runner-k8s`); data moves only when you run an action.
- It is dump-only, with no ongoing replication; writes to the source after the dump are not copied. Use `mongo_dump_restore/dump_restore` for MongoDB.

## Common overrides
- `spec.source` and `spec.target`: host, port, user and password (reference blueprint secrets) per environment.
- `spec.databases`: one entry per database, mapping `source_db` to `target_db`, with `exclude_tables` and whether routines, triggers and events are included.
- `spec.options.allow_target_reset`: true lets `dump-restore-k8s` and `reset-target-db-k8s` drop and recreate the configured target databases; keep it false until you mean to overwrite.
- `spec.options.allow_charset_mismatch`, `spec.options.allow_collation_mismatch` and `spec.options.allow_non_innodb`: set only after you have checked the mismatch preflight reported.
- `spec.options.existing_service_account_name`: run the jobs under an existing ServiceAccount; then no ServiceAccount, Role or RoleBinding is created.
- `spec.namespace` and `spec.tolerations`: where the job pods run.

## Constraints & gotchas
- The source is never written. Only databases listed in `spec.databases` can be dropped, guarded by `spec.options.allow_target_reset` and a check that the target database is configured.
- When the target already has tables and reset is off, `dump-restore-k8s` refuses (the Mongo variant verifies instead).
- Preflight refuses on charset, collation or `max_allowed_packet` mismatch and on non-InnoDB tables, unless the matching `allow_*` option is set. Non-InnoDB tables are not consistent under `--single-transaction`.
- `DEFINER` clauses are stripped by default (`spec.options.strip_definers`), so restored views and routines run as the restoring user.
- Verification compares table and row counts only, not contents.
- Progress is checkpointed per database in the `<name>-state` ConfigMap, so the runner needs get/create/patch/update on configmaps in `spec.namespace`.
- Credentials are kept in the `<name>-credentials` Secret and reach the pods as secret env, not inline in the CronJob.

## Decisions
### Credentials live in a Secret, not the CronJob spec
- **Decision:** source, target and Slack credentials go into a `<name>-credentials` Secret read through `secretKeyRef`.
- **Why:** commit f0eabbca (#455) "keep runner credentials out of CronJob specs", so they do not appear in the CronJob manifest.
- **Applies to:** `spec.source.admin_password`, `spec.target.admin_password`, `spec.slack.token_secret`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
