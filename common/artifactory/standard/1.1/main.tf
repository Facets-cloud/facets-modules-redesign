module "name" {
  for_each        = var.instance.spec.registries
  source          = "github.com/Facets-cloud/facets-utility-modules//name"
  is_k8s          = true
  globally_unique = false
  resource_type   = "artifactory"
  resource_name   = replace(lower("${local.name}-${each.key}"), "_", "-")
  environment     = var.environment
  limit           = 52
}

# An explicit flag, not a lookup: a data-source-driven count breaks plans when
# the cluster is created in the same release.
resource "kubernetes_namespace_v1" "system" {
  count = local.create_system_namespace ? 1 : 0
  metadata {
    name   = local.system_namespace
    labels = { "app.kubernetes.io/managed-by" = "facets-artifactories" }
  }
}

resource "kubernetes_service_account_v1" "puller" {
  metadata {
    name      = local.service_account
    namespace = local.system_namespace
    labels    = local.labels
  }
  automount_service_account_token = false
  depends_on                      = [kubernetes_namespace_v1.system]
}

# Least privilege: create secrets, and get/patch only the pull secrets this
# module owns, only in the target namespaces. Nothing cluster-wide.
resource "kubernetes_role_v1" "puller" {
  for_each = local.namespace_secrets
  metadata {
    name      = "registry-puller-${local.name}"
    namespace = each.key
    labels    = local.labels
  }
  rule {
    api_groups = [""]
    resources  = ["secrets"]
    verbs      = ["create"]
  }
  rule {
    api_groups     = [""]
    resources      = ["secrets"]
    resource_names = each.value
    verbs          = ["get", "patch"]
  }
}

resource "kubernetes_role_binding_v1" "puller" {
  for_each = local.namespace_secrets
  metadata {
    name      = "registry-puller-${local.name}"
    namespace = each.key
    labels    = local.labels
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.puller[each.key].metadata[0].name
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.puller.metadata[0].name
    namespace = local.system_namespace
  }
}

resource "kubernetes_cron_job_v1" "refresher" {
  for_each = local.registries
  metadata {
    name      = each.value.secret_name
    namespace = local.system_namespace
    labels    = local.labels
  }
  spec {
    schedule                      = each.value.schedule
    concurrency_policy            = "Forbid"
    starting_deadline_seconds     = 300
    successful_jobs_history_limit = 1
    failed_jobs_history_limit     = 1
    job_template {
      metadata {}
      spec {
        backoff_limit = 4
        template {
          metadata {
            labels = local.labels
          }
          spec {
            service_account_name            = kubernetes_service_account_v1.puller.metadata[0].name
            automount_service_account_token = false
            restart_policy                  = "Never"
            node_selector                   = local.node_selector
            dynamic "toleration" {
              for_each = local.tolerations
              content {
                key      = toleration.value.key
                operator = toleration.value.operator
                value    = toleration.value.value
                effect   = toleration.value.effect
              }
            }
            security_context {
              run_as_non_root = true
              run_as_user     = 65534
              run_as_group    = 65534
              fs_group        = 65534
              seccomp_profile {
                type = "RuntimeDefault"
              }
            }
            init_container {
              name    = "ecr-login"
              image   = local.aws_cli_image
              command = ["/bin/sh", "-c", file("${path.module}/refresh.sh")]
              env {
                name  = "AWS_ROLE_ARN"
                value = each.value.role_arn
              }
              env {
                name  = "AWS_WEB_IDENTITY_TOKEN_FILE"
                value = "/var/run/secrets/sts.amazonaws.com/token"
              }
              env {
                name  = "AWS_ROLE_SESSION_NAME"
                value = "registry-puller"
              }
              env {
                name  = "AWS_REGION"
                value = each.value.region
              }
              env {
                name  = "REGISTRY"
                value = each.value.registry
              }
              env {
                name  = "SECRET_MANIFEST"
                value = local.manifests[each.key]
              }
              env {
                name  = "HOME"
                value = "/tmp"
              }
              resources {
                requests = { cpu = "50m", memory = "128Mi" }
                limits   = { memory = "256Mi" }
              }
              security_context {
                allow_privilege_escalation = false
                read_only_root_filesystem  = true
                capabilities {
                  drop = ["ALL"]
                }
              }
              volume_mount {
                name       = "sts-token"
                mount_path = "/var/run/secrets/sts.amazonaws.com"
                read_only  = true
              }
              volume_mount {
                name       = "work"
                mount_path = "/work"
              }
              volume_mount {
                name       = "tmp"
                mount_path = "/tmp"
              }
            }
            container {
              name  = "apply-secret"
              image = local.kubectl_image
              args  = ["apply", "--server-side", "--force-conflicts", "--field-manager=registry-puller", "-f", "/work/secrets.yaml"]
              env {
                name  = "HOME"
                value = "/tmp"
              }
              resources {
                requests = { cpu = "20m", memory = "64Mi" }
                limits   = { memory = "128Mi" }
              }
              security_context {
                allow_privilege_escalation = false
                read_only_root_filesystem  = true
                capabilities {
                  drop = ["ALL"]
                }
              }
              volume_mount {
                name       = "kube-api-access"
                mount_path = "/var/run/secrets/kubernetes.io/serviceaccount"
                read_only  = true
              }
              volume_mount {
                name       = "work"
                mount_path = "/work"
                read_only  = true
              }
              volume_mount {
                name       = "tmp"
                mount_path = "/tmp"
              }
            }
            volume {
              name = "sts-token"
              projected {
                sources {
                  service_account_token {
                    audience           = "sts.amazonaws.com"
                    expiration_seconds = 3600
                    path               = "token"
                  }
                }
              }
            }
            volume {
              name = "kube-api-access"
              projected {
                sources {
                  service_account_token {
                    expiration_seconds = 3600
                    path               = "token"
                  }
                }
                sources {
                  config_map {
                    name = "kube-root-ca.crt"
                    items {
                      key  = "ca.crt"
                      path = "ca.crt"
                    }
                  }
                }
                sources {
                  downward_api {
                    items {
                      path = "namespace"
                      field_ref {
                        field_path = "metadata.namespace"
                      }
                    }
                  }
                }
              }
            }
            volume {
              name = "work"
              empty_dir {
                medium     = "Memory"
                size_limit = "1Mi"
              }
            }
            volume {
              name = "tmp"
              empty_dir {
                medium     = "Memory"
                size_limit = "16Mi"
              }
            }
          }
        }
      }
    }
  }
  depends_on = [kubernetes_role_binding_v1.puller]
}

# One-off run at install so pulls work before the first scheduled refresh.
# Same pod as the CronJob; fails the release if the pull role is not usable.
resource "kubernetes_job_v1" "initial" {
  for_each            = local.registries
  wait_for_completion = true
  timeouts {
    create = "5m"
    update = "5m"
  }
  metadata {
    name      = "${each.value.secret_name}-initial"
    namespace = local.system_namespace
    labels    = local.labels
  }
  spec {
    backoff_limit = 4
    template {
      metadata {
        labels = local.labels
      }
      spec {
        service_account_name            = kubernetes_service_account_v1.puller.metadata[0].name
        automount_service_account_token = false
        restart_policy                  = "Never"
        node_selector                   = local.node_selector
        dynamic "toleration" {
          for_each = local.tolerations
          content {
            key      = toleration.value.key
            operator = toleration.value.operator
            value    = toleration.value.value
            effect   = toleration.value.effect
          }
        }
        security_context {
          run_as_non_root = true
          run_as_user     = 65534
          run_as_group    = 65534
          fs_group        = 65534
          seccomp_profile {
            type = "RuntimeDefault"
          }
        }
        init_container {
          name    = "ecr-login"
          image   = local.aws_cli_image
          command = ["/bin/sh", "-c", file("${path.module}/refresh.sh")]
          env {
            name  = "AWS_ROLE_ARN"
            value = each.value.role_arn
          }
          env {
            name  = "AWS_WEB_IDENTITY_TOKEN_FILE"
            value = "/var/run/secrets/sts.amazonaws.com/token"
          }
          env {
            name  = "AWS_ROLE_SESSION_NAME"
            value = "registry-puller"
          }
          env {
            name  = "AWS_REGION"
            value = each.value.region
          }
          env {
            name  = "REGISTRY"
            value = each.value.registry
          }
          env {
            name  = "SECRET_MANIFEST"
            value = local.manifests[each.key]
          }
          env {
            name  = "HOME"
            value = "/tmp"
          }
          resources {
            requests = { cpu = "50m", memory = "128Mi" }
            limits   = { memory = "256Mi" }
          }
          security_context {
            allow_privilege_escalation = false
            read_only_root_filesystem  = true
            capabilities {
              drop = ["ALL"]
            }
          }
          volume_mount {
            name       = "sts-token"
            mount_path = "/var/run/secrets/sts.amazonaws.com"
            read_only  = true
          }
          volume_mount {
            name       = "work"
            mount_path = "/work"
          }
          volume_mount {
            name       = "tmp"
            mount_path = "/tmp"
          }
        }
        container {
          name  = "apply-secret"
          image = local.kubectl_image
          args  = ["apply", "--server-side", "--force-conflicts", "--field-manager=registry-puller", "-f", "/work/secrets.yaml"]
          env {
            name  = "HOME"
            value = "/tmp"
          }
          resources {
            requests = { cpu = "20m", memory = "64Mi" }
            limits   = { memory = "128Mi" }
          }
          security_context {
            allow_privilege_escalation = false
            read_only_root_filesystem  = true
            capabilities {
              drop = ["ALL"]
            }
          }
          volume_mount {
            name       = "kube-api-access"
            mount_path = "/var/run/secrets/kubernetes.io/serviceaccount"
            read_only  = true
          }
          volume_mount {
            name       = "work"
            mount_path = "/work"
            read_only  = true
          }
          volume_mount {
            name       = "tmp"
            mount_path = "/tmp"
          }
        }
        volume {
          name = "sts-token"
          projected {
            sources {
              service_account_token {
                audience           = "sts.amazonaws.com"
                expiration_seconds = 3600
                path               = "token"
              }
            }
          }
        }
        volume {
          name = "kube-api-access"
          projected {
            sources {
              service_account_token {
                expiration_seconds = 3600
                path               = "token"
              }
            }
            sources {
              config_map {
                name = "kube-root-ca.crt"
                items {
                  key  = "ca.crt"
                  path = "ca.crt"
                }
              }
            }
            sources {
              downward_api {
                items {
                  path = "namespace"
                  field_ref {
                    field_path = "metadata.namespace"
                  }
                }
              }
            }
          }
        }
        volume {
          name = "work"
          empty_dir {
            medium     = "Memory"
            size_limit = "1Mi"
          }
        }
        volume {
          name = "tmp"
          empty_dir {
            medium     = "Memory"
            size_limit = "16Mi"
          }
        }
      }
    }
  }
  depends_on = [kubernetes_role_binding_v1.puller]
}
