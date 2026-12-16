variable "instance" {
  type = object({
    spec = object({
      create_system_namespace = optional(bool, true)
      copy_to_all_namespaces  = optional(bool, false)
      registries = map(object({
        registry   = string
        role_arn   = string
        region     = optional(string)
        namespaces = optional(list(string))
        schedule   = optional(string)
      }))
    })
    metadata = optional(object({
      name      = optional(string)
      namespace = optional(string)
      labels    = optional(map(string))
    }), {})
  })
  description = "Instance configuration for the artifactories module"

  validation {
    condition = alltrue([
      for r in values(var.instance.spec.registries) :
      can(regex("^[0-9]{12}\\.dkr\\.ecr\\.[a-z0-9-]+\\.amazonaws\\.com(\\.cn)?$", r.registry))
    ])
    error_message = "Each registry must be an ECR registry host such as 111122223333.dkr.ecr.us-east-1.amazonaws.com (no scheme, no path)."
  }

  validation {
    condition = alltrue([
      for r in values(var.instance.spec.registries) :
      can(regex("^arn:aws(-cn|-us-gov)?:iam::[0-9]{12}:role/.+$", r.role_arn))
    ])
    error_message = "Each role_arn must be an IAM role ARN such as arn:aws:iam::111122223333:role/ecr-pull-my-cluster."
  }
}

variable "instance_name" {
  type        = string
  default     = ""
  description = "Unique architectural name for the resource"
}

variable "inputs" {
  type = object({
    kubernetes_details = object({
      attributes = object({
        cluster_endpoint       = string
        cluster_ca_certificate = string
        token                  = optional(string)
      })
    })
    kubernetes_node_pool_details = optional(object({
      node_selector = optional(map(string))
      taints = optional(map(object({
        key    = string
        value  = string
        effect = string
      })))
    }), {})
  })
  description = "Input dependencies from other modules"
}

variable "environment" {
  type = object({
    name        = string
    unique_name = string
    namespace   = string
    cloud_tags  = map(string)
  })
  default = {
    name        = ""
    unique_name = ""
    namespace   = "default"
    cloud_tags  = {}
  }
  description = "Environment-specific configuration"
}
