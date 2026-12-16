terraform {
  required_providers {
    facets = {
      source  = "Facets-cloud/facets"
      version = ">= 1.4.0"
    }
    # application/2.1 uses set_sensitive blocks, which helm 3.x removed.
    helm = {
      source  = "hashicorp/helm"
      version = "2.17.0"
    }
  }
  required_version = ">= 1.4"
}
