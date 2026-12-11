# cloud_tasks / queue

## Select when
- A Cloud Run service (`cloud_run/cpu` or `cloud_run/gpu`) should process work asynchronously: clients POST a task body to the queue's `api_endpoint` and Cloud Tasks delivers it to the service with retries and an OIDC token.
- The queue targets exactly one service at one path. For fan-out to many subscribers use Pub/Sub; for scheduled batch work use `cloud_run/cpu_job`.

## Common overrides
- `spec.target_path`: path on the service that receives tasks (default `/process`).
- `spec.retry_config`: `max_attempts` (default 3), `min_backoff` (`10s`), `max_backoff` (`3600s`), `max_doublings` (4).
- `spec.region`: queue region when Cloud Tasks is not available in the service's region; empty uses the service's location.

## Constraints & gotchas
- URL, OIDC token and `Content-Type: application/json` are set on the queue; tasks created with their own URL or headers are overridden.
- `max_concurrent_dispatches` is set to the service's `max_instances` (10 if it has none), so raising the service's max instances raises queue throughput on the next release.
- `max_retry_duration` is fixed at `0s` (no time limit); only `max_attempts` stops retries.
- The invoker service account ID is the instance name plus `-inv`, cut to 28 characters; two queues whose names share the first 24 characters collide.
- The queue name cannot be reused for about 7 days after deletion (Cloud Tasks rule), so delete-and-recreate with the same instance name fails in that window.
- Clients need `roles/cloudtasks.enqueuer` on the queue to create tasks; the module does not grant it.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
