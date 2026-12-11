# cloud_run / cpu_job

## Select when
- A container should run to completion on demand or on a schedule (batch, migrations, reports) as a Cloud Run job, with parallel tasks and retries.
- For request-serving containers use `cloud_run/cpu`; for GPU batch work use `cloud_run/gpu_job`.

## Common overrides
- `spec.container.image`: required; `command` and `args` override the image entrypoint.
- `spec.resources.cpu` / `spec.resources.memory`: default `2` / `4Gi`.
- `spec.job.task_count` and `spec.job.parallelism` (default 1 / 1), `spec.job.max_retries` (default 3), `spec.job.task_timeout` (default `3600s`).
- `spec.env` (plain values), spec.secrets`: env vars read from existing Secret Manager secrets (`secret_name`, optional `version`, default `latest`). The runtime service account needs `roles/secretmanager.secretAccessor` on them.
- `spec.service_account`: runtime identity; empty uses the default compute service account.
- `spec.vpc_access.enabled`: uses the connector from `inputs.network`.

## Constraints & gotchas
- The module only defines the job; it never runs it. Trigger it with a POST to `execution_uri` (or Cloud Scheduler) as a principal with `run.jobs.run`.
- `spec.job.task_timeout` is per task; a timed-out task counts as a failed attempt.
- `deletion_protection` is fixed to false.
- The module enables `run.googleapis.com` and never disables it.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
