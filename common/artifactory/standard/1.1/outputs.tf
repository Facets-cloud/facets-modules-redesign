locals {
  # Same shape as 1.0 so consumers (service, ingress, ...) keep working.
  secrets           = distinct(concat([for r in values(local.registries) : r.secret_name], [for m in values(module.name_dockerhub) : m.name], local.additional_pull_secrets))
  output_interfaces = {}
  output_attributes = {
    registry_secrets_list   = [for s in local.secrets : { name = s }]
    registry_secret_objects = { for s in local.secrets : s => [{ name = s }] }
  }
}
