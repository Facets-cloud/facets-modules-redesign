locals {
  metadata      = var.instance.metadata
  name          = coalesce(local.metadata.name, var.instance_name)
  env_namespace = coalesce(local.metadata.namespace, var.environment.namespace, "default")
  labels        = coalesce(local.metadata.labels, {})

  # Per instance and in the environment namespace, so environments sharing a
  # cluster never collide. The pull role trust policy pins exactly this:
  # sub = system:serviceaccount:<env namespace>:registry-puller-<instance name>
  service_account = "registry-puller-${replace(lower(local.name), "_", "-")}"
  rbac_name       = "${local.service_account}-${local.env_namespace}"

  # Opt-in: also write each secret to `default` labelled for the pre-existing
  # facets-secret-copier, which replicates it into every namespace.
  copy_to_all_namespaces = var.instance.spec.copy_to_all_namespaces

  # Official images pinned by multi-arch index digest. Neither ships both tools:
  # aws-cli has a shell but no kubectl; registry.k8s.io/kubectl has no shell.
  aws_cli_image = "public.ecr.aws/aws-cli/aws-cli:2.44.1@sha256:376715c9991e3370ee6580edaf4eaf488a4d9a04274b35bd9db76771f9e0d959"
  kubectl_image = "registry.k8s.io/kubectl:v1.35.12@sha256:6c5c828dd5bfeb75788e968820ce2048b625729e1f806ef8c6c24f711f562734"

  registries = {
    for key, r in var.instance.spec.registries : key => {
      registry = r.registry
      role_arn = r.role_arn
      region   = coalesce(r.region, split(".", r.registry)[3])
      namespaces = distinct(concat(
        coalescelist(coalesce(r.namespaces, []), [local.env_namespace]),
        local.copy_to_all_namespaces ? ["default"] : []
      ))
      schedule    = "5 */${r.refresh_interval_hours} * * *"
      secret_name = module.name[key].name
    }
  }

  # Existing pull secrets (Docker Hub, GAR, ACR, ...) passed through to the
  # output unchanged, so services keep them after moving off 1.0.
  additional_pull_secrets = distinct(var.instance.spec.additional_pull_secrets)

  # target namespace => pull secret names this module owns there (RBAC scope)
  namespace_secrets = {
    for ns in distinct(flatten([for r in values(local.registries) : r.namespaces])) :
    ns => [for r in values(local.registries) : r.secret_name if contains(r.namespaces, ns)]
  }

  # Rendered Secret manifests; the refresher swaps the placeholder for the
  # freshly minted base64 .dockerconfigjson and server-side applies the result.
  manifests = {
    for key, r in local.registries : key => join("", [
      for ns in r.namespaces : "---\n${yamlencode({
        apiVersion = "v1"
        kind       = "Secret"
        type       = "kubernetes.io/dockerconfigjson"
        metadata = {
          name      = r.secret_name
          namespace = ns
          labels    = local.copy_to_all_namespaces && ns == "default" ? merge(local.labels, { "secret-copier" = "yes" }) : local.labels
        }
        data = { ".dockerconfigjson" = "__DOCKERCONFIGJSON__" }
      })}"
    ])
  }

  node_pool     = var.inputs.kubernetes_node_pool_details
  node_selector = coalesce(local.node_pool.node_selector, {})
  # Same default as 1.0: with no node pool taints, tolerate everything so the
  # install Job is never stuck Pending on clusters with only tainted pools.
  tolerations = length(coalesce(local.node_pool.taints, {})) > 0 ? [
    for t in values(local.node_pool.taints) : {
      key      = t.key
      operator = "Equal"
      value    = t.value
      effect   = t.effect
    }
  ] : [{ key = null, operator = "Exists", value = null, effect = null }]
}
