locals {
  # Same shape as 1.0 so consumers (service, ingress, ...) keep working.
  secrets           = [for r in values(local.registries) : r.secret_name]
  output_interfaces = {}
  output_attributes = {
    registry_secrets_list   = [for s in local.secrets : { name = s }]
    registry_secret_objects = { for s in local.secrets : s => [{ name = s }] }
  }
}
