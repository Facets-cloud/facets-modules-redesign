# helm / k8s_standard

## Select when
- You need to install a third-party Helm chart from a chart repository (HTTPS or OCI) with your own values, and no dedicated module exists for that software.
- For charts in a Git repository use `helm/k8s_git`.

## Common overrides
- `spec.helm.chart`, `spec.helm.repository`, `spec.helm.version`: pin the version.
- `spec.values`: required, the chart values.
- `spec.helm.namespace`: defaults to the environment namespace; created if missing.
- `spec.helm.repository_username` / `repository_password`: for private repositories. Store the password as a secret reference.
- `spec.helm.wait`: default true.

## Constraints & gotchas
- The release name is the resource name; renaming the resource uninstalls the release and installs a new one.
- An empty `spec.helm.version` installs the latest chart version on every release.
- A `prometheus_id` value is always added to the chart values (empty unless `inputs.prometheus_details` is wired); a chart with a strict values schema can reject it.
- The timeout is 300s unless the spec sets `helm.timeout`; long installs fail the apply.
- `cleanup_on_fail` is always on.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
