terraform {
  required_version = ">= 1.4"

  required_providers {
    # application/2.1 uses set_sensitive blocks, which helm 3.x removed.
    helm = {
      source  = "hashicorp/helm"
      version = "2.17.0"
    }
  }
}
