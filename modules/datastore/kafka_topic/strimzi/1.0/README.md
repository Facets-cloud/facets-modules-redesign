# kafka_topic / strimzi 1.0

Kafka topics managed by Strimzi Topic Operator

- **Clouds:** aws, azure, gcp, kubernetes

See [usage.md](usage.md) for when to pick this module, common overrides, gotchas and its changelog.

## What it creates

- No Terraform resources of its own.

Through modules:

- `github.com/Facets-cloud/facets-utility-modules//any-k8s-resources`
- `github.com/Facets-cloud/facets-utility-modules//name`

## Inputs

| Input | Type | Required |
|---|---|---|
| `kubernetes_cluster` | `@facets/kubernetes-details` | yes |
| `kafka_cluster` | `@facets/kafka` | yes |

## Outputs

| Output | Type |
|---|---|
| `default` | `@facets/kafka-topic` |

## Spec

Top-level fields: `topics`. The full schema is in `facets.yaml`.
