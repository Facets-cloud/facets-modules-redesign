# secret_manager / gcp

Creates one GCP Secret Manager secret per entry defined in the secrets and variables maps. Values are sourced from existing Facets project secrets or variables. All secrets share the same replication policy, labels, and rotation configuration. New secret versions must be added manually.

- **Intent / flavor / version:** `secret_manager` / `gcp` / `1.0`
- **Clouds:** gcp
- **Inputs:** `cloud_account` (@facets/gcp_cloud_account)
- **Outputs:** `default` (@facets/secret_manager)

## What it creates

- `google_secret_manager_secret`
- `google_secret_manager_secret_version`

## Usage

When to select this module, the overrides that matter, constraints and decisions are in [usage.md](usage.md).
