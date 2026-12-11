# facets_default_providers / default

## Select when
- A capillary-cloud-tf environment migrated from the old Python IaC generator has state bound to legacy provider aliases (today `aws3tooling`), and its modules need that provider to keep planning without state surgery.
- Not for new environments; new modules take providers from a `cloud_account` resource.

## Common overrides
- None: the module has no spec fields. Only the resource name matters, and it must be `default`.

## Constraints & gotchas
- The blueprint resource must be named `default`; only the default resource is emitted un-aliased, which matches the legacy state shape.
- It has no spec and creates no resources. The `aws3tooling` provider (hashicorp/aws 3.74.0) reads region and credentials from the release pod's environment variables (`AWS_REGION`, `AWS_ACCESS_KEY_ID`, ...).
- The release runner image must place the aws 3.74.0 binary under the `hashicorp/aws3tooling` provider path; without that image change `terraform init` fails.
- Consumers declare a `default_providers` input of type `@facets/facets_default_providers` and list `aws3tooling` under `providers`.
- The output has no attributes.

## Decisions
### Configuration comes only from pod environment variables
- **Decision:** the module exposes no spec fields.
- **Why:** the legacy provider configuration was always injected through the pod environment (commit 5ddbb270).

### A dedicated output type
- **Decision:** the output type is `@facets/facets_default_providers`, not `@facets/aws_cloud_account`.
- **Why:** so legacy alias providers are never wired by mistake into modules that expect a regular AWS cloud account (commit de8452c7; README "Why a dedicated output type").

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
