# artifactories / standard

## Select when
- Workloads on a Kubernetes cluster pull images from private registries that are registered as artifactories in the Facets control plane (ECR or Docker-compatible registries). The module creates the image pull secrets and keeps ECR tokens fresh.
- One instance per environment is the norm; `service` modules reference the resulting secrets. It does not create registries; for a GCP Artifact Registry repository use `artifact_registry/gcp`.

## Common overrides
- `spec.include_all`: true pulls every registry mapped to the project. It defaults to true when `spec.artifactories` is empty and to false when it is set.
- `spec.artifactories`: map of registries to include when not all are wanted; each entry's `name` must match a registry name in the control plane.

## Constraints & gotchas
- Registry credentials are read at plan time by `artifactory-fetcher.py` from the CP release workspace (`/sources/primary/capillary-cloud-tf`), so the module only plans inside a Facets release.
- ECR registries get a CronJob (every 3 hours at minute 5) plus an initial Job that refresh the ECR token into a secret, using the registry's stored AWS key and secret. The initial Job must finish within 3 minutes or the apply fails.
- The refresher runs `facetscloud/aws-kubectl:1.7.0` on `amd64` nodes (plus the node pool's labels). With no node pool taints it tolerates everything.
- The ECR CronJob name is limited to 52 characters; a long instance name plus registry key fails the precondition.
- Docker-compatible registries share one `kubernetes.io/dockerconfigjson` secret named after the instance; if two registries have the same URI, each gets its own secret instead.
- All secrets are created in the environment namespace and labelled `secret-copier: yes`.
- `inputs.kubernetes_node_pool_details` is required; the refresher pods use its node selector and taints.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
