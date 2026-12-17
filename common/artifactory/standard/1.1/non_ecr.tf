# Opt-in carry-over of 1.0's non-ECR (Docker Hub, GAR, ACR, ...) pull secrets.
# Same logic and Terraform addresses as 1.0's registry_secret.tf, so a mixed
# env upgrades 1.0 -> 1.1 with no destroy/recreate of these secrets.
# deploymentcontext.json is read only when include_non_ecr_registries is true,
# and ECR entries in it are ignored: ECR stays keyless.
locals {
  include_non_ecr  = var.instance.spec.include_non_ecr_registries
  non_ecr_names    = var.instance.spec.non_ecr_registry_names
  non_ecr_all      = local.include_non_ecr ? jsondecode(file("../deploymentcontext.json"))["artifactoryDetails"] : []
  non_ecr_selected = length(local.non_ecr_names) == 0
  non_ecr_known    = [for a in local.non_ecr_all : a["name"] if lookup(a, "artifactoryType", "ECR") != "ECR"]
  non_ecr_unknown  = [for n in local.non_ecr_names : n if !contains(local.non_ecr_known, n)]
  artifactories_dockerhub = {
    for a in local.non_ecr_all : a["name"] => a
    if lookup(a, "artifactoryType", "ECR") != "ECR" && (local.non_ecr_selected || contains(local.non_ecr_names, a["name"]))
  }
  artifact_uri      = [for a in local.artifactories_dockerhub : a["uri"]]
  has_duplicate_uri = length(distinct(local.artifact_uri)) != length(local.artifact_uri)
  secret_metadata = !local.has_duplicate_uri ? (length(local.artifactories_dockerhub) == 0 ? {} : {
    (local.name) = {
      dockerconfigjson = jsonencode({
        auths = {
          for key, value in local.artifactories_dockerhub : value.uri => {
            username = value.username
            password = value.password
            email    = lookup(value, "email", "no@email.com")
            auth     = base64encode("${value.username}:${value.password}")
          }
        }
      })
    }
    }) : {
    for key, value in local.artifactories_dockerhub : "${local.name}-${key}" => {
      dockerconfigjson = jsonencode({
        auths = {
          (value.uri) = {
            username = value.username
            password = value.password
            email    = lookup(value, "email", "no@email.com")
            auth     = base64encode("${value.username}:${value.password}")
          }
        }
      })
    }
  }
}

resource "terraform_data" "non_ecr_names_check" {
  count = local.include_non_ecr ? 1 : 0
  lifecycle {
    precondition {
      condition     = length(local.non_ecr_unknown) == 0
      error_message = "non_ecr_registry_names contains names that are not non-ECR registries mapped to this project: ${join(", ", local.non_ecr_unknown)}. Known non-ECR registries: ${join(", ", local.non_ecr_known)}."
    }
  }
}

module "name_dockerhub" {
  for_each        = local.secret_metadata
  source          = "github.com/Facets-cloud/facets-utility-modules//name"
  is_k8s          = true
  globally_unique = false
  resource_type   = "registry"
  resource_name   = replace(lower("${local.name}-${each.key}"), "_", "-")
  environment     = var.environment
  limit           = 63
}

resource "kubernetes_secret_v1" "registry_secret" {
  for_each = local.secret_metadata
  metadata {
    name      = module.name_dockerhub[each.key].name
    namespace = local.env_namespace
    labels    = local.labels
  }
  data = {
    ".dockerconfigjson" : each.value.dockerconfigjson
  }
  type = "kubernetes.io/dockerconfigjson"
}
