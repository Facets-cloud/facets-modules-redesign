# redis_dump_restore / dump_restore

## Select when
- You copy Redis data one time from a source to a target, key by key (`SCAN` → `DUMP`/`PTTL` → `RESTORE`), run from inside a Kubernetes cluster that can reach both.
- The apply installs only suspended CronJobs, a state ConfigMap and six Kubernetes actions (`preflight-checks-k8s`, `dump-restore-k8s`, `reset-target-db-k8s`, `verify-restore-k8s`, `show-status-k8s`, `debug-runner-k8s`); data moves only when you run an action.
- It is a warm copy, not replication; writes after the copy are not carried over. Run it close to cutover, or re-run to top up.

## Common overrides
- `spec.source` and `spec.target`: host, port, auth token (blueprint secret reference) and TLS per side.
- `spec.datasets`: one entry per source DB index and key pattern, mapped to a target DB index.
- `spec.options.allow_target_reset`: true lets `reset-target-db-k8s` and a non-empty-target `dump-restore-k8s` run `FLUSHDB` on the configured target indexes; keep it false until you mean to overwrite.
- `spec.options.restore_engine`: `shell` (default, `redis-cli`) or `redis-shake`, which large managed sources that block `SYNC`/`PSYNC` need; tune with the `redis_shake_*` options.
- `spec.options.restore_replace`: true overwrites keys that already exist on the target when topping up.
- `spec.namespace` and `spec.tolerations`: where the job pods run.

## Constraints & gotchas
- The source is never written. Only DB indexes listed in `spec.datasets` can be flushed, guarded by `spec.options.allow_target_reset` and a check that the index is configured.
- Verification compares per-DB key counts and a sample of keys (`spec.options.sample_limit`), not every key.
- The `spec.slack` fields have no effect: the runner script makes no Slack calls, unlike the Mongo and MySQL variants.
- Progress is checkpointed per dataset in the `<name>-state` ConfigMap, so the runner needs get/create/patch/update on configmaps in `spec.namespace`.
- The CronJobs never run on their own (schedule Feb 31); only the actions run them.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
