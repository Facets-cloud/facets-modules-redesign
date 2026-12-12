# grafana_dashboards / k8s 1.0

Deploy Grafana dashboards as ConfigMaps with auto-discovery labels. Paste dashboard JSON exported from Grafana.

- **Clouds:** aws, azure, gcp, kubernetes

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- `kubernetes_config_map`

## Inputs

| Input | Type | Required |
|---|---|---|
| `kubernetes_details` | `@facets/kubernetes-details` | yes |
| `prometheus` | `@facets/prometheus` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/grafana_dashboards` |

## Spec

Top-level fields: `dashboards`. The full schema is in `facets.yaml`.
