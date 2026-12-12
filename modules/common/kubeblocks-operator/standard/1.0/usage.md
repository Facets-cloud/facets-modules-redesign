# kubeblocks-operator / standard

## Select when
- A cluster should run databases through KubeBlocks: the module installs the CRDs, the operator in `kb-system` and the PostgreSQL, MySQL, MongoDB, Redis and Kafka engine addons (1.0.1). The `kubeblocks` datastore flavors depend on it.

## Common overrides
- `spec.version`: required, KubeBlocks version (default `1.0.1`); also selects the CRD file downloaded from GitHub.
- `spec.database_addons`: switch off engines you do not use.
- `spec.high_availability.replicas` (default 1) and `spec.high_availability.enable_pdb`: use 2 and true in production.
- `spec.resources`: operator CPU and memory requests and limits.

## Constraints & gotchas
- The operator release and every addon release have `prevent_destroy`: while the resource stays enabled, switching off an addon after it was installed, or a change that replaces a release, fails the apply.
- Disabling or deleting the resource destroys the operator and its addons: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Remove the databases that use them first. Order: disable the consumers and the resource → release → verify → delete.
- CRDs are installed by a Job in the `default` namespace that downloads them from github.com and applies them with `kubectl` (15-minute timeout); the cluster needs egress to GitHub and public registries.
- The Job's service account `kb-crd-installer` gets a ClusterRole that can create and update any CRD.
- Addon versions are fixed at 1.0.1 in the module.
- The operator release is not awaited (`wait = false`); the module waits a fixed 60s before installing addons.
- Only one instance per cluster: the namespace, release names and installer names are fixed.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
