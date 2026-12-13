# cloud_account / aws_provider

## Select when
- Modules in an AWS environment need an `aws` provider (6.9.0) that assumes the role of a cloud account already linked in the Facets control plane. Wire its output to every module's `cloud_account` input.
- It creates no AWS resources. For Azure, GCP and other clouds use the matching `cloud_account` flavor.

## Common overrides
- `spec.cloud_account`: required, per environment (override-only). The linked CP cloud account.
- `spec.region`: required, per environment (override-only). Region for the provider and for downstream modules that read `aws_region`.

## Constraints & gotchas
- Credentials are read at plan time by the CP's `secret-fetcher.py` (`/sources/primary/capillary-cloud-tf`), so the module only plans inside a Facets release, not locally.
- The provider assumes the account's role with its external ID; the session name contains `uuid()`, so it differs on every run.
- `aws_account_id` is parsed from the role ARN and is null if the account stores something other than an ARN.
- `skip_region_validation` is on, so a mistyped `spec.region` fails later at the first API call, not at provider setup.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
