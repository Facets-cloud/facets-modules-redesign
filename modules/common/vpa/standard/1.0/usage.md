# vpa / standard

## Select when
- You want Vertical Pod Autoscaler recommendations for right-sizing workloads: installs the Fairwinds `vpa` chart with the recommender reading history from the `prometheus_details` input.
- By default it only recommends; it changes no pod resources until the updater and admission controller are enabled.

## Common overrides
- `spec.updater.enabled` and `spec.admission_controller.enabled`: turn both on to let VPA apply recommendations (evicting pods and rewriting requests at admission). Off by default.
- `spec.recommender.storage`: `prometheus` (default, uses the Prometheus input's `prometheus_url`) or `memory`, which keeps history only in the recommender pod.
- `spec.recommender.size`: recommender CPU and memory requests and limits.
- `spec.recommender.configuration`: extra recommender arguments, merged over the module's.
- `spec.helm_values`: extra chart values, applied last.

## Constraints & gotchas
- The recommender reads pod labels from kube-state-metrics (`job="kube-state-metrics"`), which the Prometheus stack must scrape.
- With `spec.create_namespace` false, `spec.namespace` must already exist.
- Pods use the node pool's node selector and taints; with no taints they fall back to the environment's default tolerations. They also request the `facets-critical` priority class.
- `spec.deployment` controls Helm behaviour (wait, atomic, timeout, recreate pods); `wait` and `atomic` are off by default, so a failed rollout can still mark the release successful.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
