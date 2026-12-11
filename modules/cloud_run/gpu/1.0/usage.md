# cloud_run / gpu

## Select when
- An HTTP container needs a GPU on Cloud Run, typically model inference: NVIDIA L4 (default) or RTX Pro 6000, one GPU per instance.
- Without a GPU use `cloud_run/cpu`; for batch GPU work use `cloud_run/gpu_job`.

## Common overrides
- `spec.container.image`, `spec.container.port`, `spec.resources.cpu` and `spec.resources.memory`: required. L4 needs at least 4 CPU and 16Gi.
- `spec.scaling.min_instances`, `max_instances`, `concurrency`: required. `min_instances: 1` avoids slow GPU cold starts at the cost of an always-on GPU.
- `spec.gpu.type`: `nvidia-l4` or `nvidia-rtx-pro-6000`; `spec.gpu.zonal_redundancy` (default false) reserves capacity in other zones at extra cost.
- `spec.health_checks.startup_probe`: TCP by default, 60s period and 10 failures, sized for model loading; switch to HTTP once the app has a readiness path.
- `spec.env` (plain values), spec.secrets`: env vars read from existing Secret Manager secrets (`secret_name`, optional `version`, default `latest`). The runtime service account needs `roles/secretmanager.secretAccessor` on them.
- `spec.vpc_access.enabled`: uses the connector from `inputs.network`.

## Constraints & gotchas
- `nvidia-rtx-pro-6000` sets `launch_stage = ALPHA` on the service; the project must have access to that GPU.
- GPU quota is per region; without quota the apply fails.
- With a GPU, CPU is always allocated (`cpu_idle = false`), so instances are billed while idle until they scale down.
- `spec.service_account` empty runs as the project's default compute service account.
- `deletion_protection` is fixed to false.
- GCS FUSE volumes are read-only by default in this flavor.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
