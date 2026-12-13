# azure_workload_identity / azure

Creates and configures Microsoft Entra Workload Identity for AKS: user-assigned managed identity, federated identity credential, and annotated Kubernetes ServiceAccount for secure pod authentication without secrets.

- **Intent / flavor / version:** `azure_workload_identity` / `azure` / `1.0`
- **Clouds:** azure
- **Inputs:** `cloud_account` (@facets/azure_cloud_account), `aks_cluster` (@facets/azure_aks)
- **Outputs:** `default` (@facets/azure_workload_identity)

## What it creates

- `azurerm_federated_identity_credential`
- `azurerm_role_assignment`
- `azurerm_user_assigned_identity`
- `kubernetes_service_account`
- `null_resource`

## Usage

When to select this module, the overrides that matter, constraints and decisions are in [usage.md](usage.md).
