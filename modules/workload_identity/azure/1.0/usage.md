# azure_workload_identity / azure

## Select when
- AKS pods need to call Azure APIs without secrets: this creates (or reuses) a user-assigned managed identity, a federated credential trusting the AKS OIDC issuer for one Kubernetes ServiceAccount, that ServiceAccount with the workload-identity annotation and label, and optional role assignments.
- The pods must also carry the label `azure.workload.identity/use: "true"` for the AKS webhook to inject tokens.

## Common overrides
- `spec.service_account_namespace` and `spec.service_account_name`: where the ServiceAccount is created; defaults `default` and `workload-identity-sa`, so override them per workload.
- `spec.role_assignments`: one entry per scope and role, such as Key Vault Secrets User on a vault.
- `spec.use_existing_identity` with `spec.existing_identity_resource_id`: reuse a managed identity instead of creating one.
- `spec.identity_name`: empty generates `workload-id-<env>-<resource name>`.

## Constraints & gotchas
- The AKS cluster must have the OIDC issuer and workload identity enabled; the federated credential uses the cluster's `oidc_issuer_url`.
- `role_definition_id` is passed as a role definition name, so use built-in role names such as `Key Vault Secrets User`, not GUIDs.
- The managed identity is created in the AKS cluster's resource group and location.
- The ServiceAccount is created by the module. Adopting an existing one (`use_existing_k8s_sa`, `annotate_k8s_sa`) is wired in `variables.tf` and `main.tf` but not exposed in the facets.yaml schema.
- Two resources with the same namespace and ServiceAccount name conflict.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
