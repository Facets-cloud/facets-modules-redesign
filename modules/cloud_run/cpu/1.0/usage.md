# cloud_run / cpu

## Select when
- A stateless HTTP container should run on Cloud Run (CPU only) with autoscaling to zero, environment values kept in Secret Manager, optional VPC connector and GCS FUSE volumes.
- For GPU inference use `cloud_run/gpu`; for run-to-completion batch work use `cloud_run/cpu_job`; for Kubernetes workloads use the `service` modules.

## Common overrides
- `spec.container.image` and `spec.container.port`: required.
- `spec.resources.cpu` / `spec.resources.memory` (default `1000m` / `512Mi`), `spec.resources.cpu_idle`, `spec.resources.startup_cpu_boost`.
- `spec.scaling.min_instances` (default 0, cold starts), `max_instances` (default 10), `concurrency` (default 80).
- `spec.env`: environment variables. Each value is stored as its own Secret Manager secret and mounted from there.
- `spec.ingress`: `all` (default), `internal` or `internal-and-cloud-load-balancing`; `spec.auth.allow_unauthenticated` makes the service public.
- `spec.cloud_permissions.gcp.roles`: extra project roles for the service's own service account.
- `spec.vpc_access`: `enabled` with `connector` (a connector name or ID) and `egress`.

## Constraints & gotchas
- The module creates a service account per service and grants it `roles/secretmanager.secretAccessor` on the whole project, plus the roles in `spec.cloud_permissions.gcp.roles`.
- An empty `spec.env` value is stored as `NOT_SPECIFIED`, not as an empty string.
- `spec.vpc_access.connector` must be set by hand; the `inputs.network` connector is not used by this flavor.
- `spec.deletion_protection` defaults to false; set it true for production so a destroy fails instead of deleting the service.
- Probes are HTTP only and off by default.
- All traffic always goes to the latest revision; there is no traffic splitting.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
