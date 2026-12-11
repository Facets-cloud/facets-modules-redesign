# mongo_dump_restore / dump_restore

## Select when
- You migrate MongoDB or DocumentDB databases one time from a source to a target with `mongodump | mongorestore`, run from inside a Kubernetes cluster that can reach both.
- The apply installs only suspended CronJobs, a state ConfigMap and six Kubernetes actions (`preflight-checks-k8s`, `dump-restore-k8s`, `reset-target-db-k8s`, `verify-restore-k8s`, `show-status-k8s`, `debug-runner-k8s`); data moves only when you run an action.
- It is dump-only, with no ongoing sync; writes to the source after the dump are not copied. Use `mysql_dump_restore/dump_restore` for MySQL.

## Common overrides
- `spec.source` and `spec.target`: host, port, user and password (reference blueprint secrets) per environment. Source TLS is on by default and target TLS off.
- `spec.databases`: one entry per database, mapping `source_db` to `target_db`, with `exclude_collections` and `preserve_uuids`.
- `spec.options.allow_target_reset`: true lets `dump-restore-k8s` and `reset-target-db-k8s` drop the configured target databases; keep it false until you mean to overwrite.
- `spec.options.num_parallel_collections` and `spec.options.gzip`: tune dump speed.
- `spec.options.existing_service_account_name`: run the jobs under an existing ServiceAccount; then no ServiceAccount, Role or RoleBinding is created.
- `spec.namespace` and `spec.tolerations`: where the job pods run.

## Constraints & gotchas
- The source is never written. Only databases listed in `spec.databases` can be dropped, guarded by `spec.options.allow_target_reset` and a check that the target database is configured.
- When the target already has collections and reset is off, `dump-restore-k8s` verifies the existing copy instead of restoring again.
- Verification compares collection and document counts only, not contents.
- Progress is checkpointed per database in the `<name>-state` ConfigMap, so the runner needs get/create/patch/update on configmaps in `spec.namespace`.
- `spec.image` must contain `mongosh`, `mongodump`, `mongorestore` and bash; the runner installs `jq` and `curl` at start when missing.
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
