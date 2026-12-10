# Deployment Actions
resource "facets_tekton_action_kubernetes" "rollout_restart_deployment" {
  count = local.enable_deployment_actions
  name  = "rollout-restart-${local.spec_type}"

  facets_resource_name = var.instance_name
  facets_environment   = var.environment
  facets_resource      = var.instance

  description = "This task performs a rollout restart of Kubernetes deployments based on labels."
  steps = [
    {
      name  = "restart-deployments"
      image = "bitnamilegacy/kubectl:1.33.4"
      env = [
        {
          name  = "RESOURCE_TYPE"
          value = local.resource_type
        },
        {
          name  = "RESOURCE_NAME"
          value = local.resource_name
        },
        {
          name  = "NAMESPACE"
          value = local.namespace
        }
      ]
      script = <<-EOT
        #!/bin/bash
        set -e
        echo "Starting Kubernetes deployment rollout restart workflow..."
        echo "Resource Type: $RESOURCE_TYPE"
        echo "Resource Name: $RESOURCE_NAME"

        # Define label selector
        LABEL_SELECTOR="resourceType=$RESOURCE_TYPE,resourceName=$RESOURCE_NAME"
        echo "Label selector: $LABEL_SELECTOR"

        # Find deployments with matching labels
        DEPLOYMENTS=$(kubectl get deployments -n $NAMESPACE -l "$LABEL_SELECTOR" -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}')

        if [ -z "$DEPLOYMENTS" ]; then
          echo "No deployments found with labels: $LABEL_SELECTOR"
          exit 0
        fi

        echo "Found deployments:"
        echo "$DEPLOYMENTS"

        echo "Performing rollout restart for deployments..."
        while IFS= read -r deployment; do
          if [ -n "$deployment" ]; then
            namespace=$NAMESPACE
            name=$(echo "$deployment" | cut -d'/' -f2)
            echo "Restarting deployment: $name in namespace: $namespace"

            kubectl rollout restart deployment "$name" -n "$namespace"
            if [ $? -eq 0 ]; then
              echo "Rollout restart initiated for $name"
              echo "Waiting for rollout to complete..."
              kubectl rollout status deployment "$name" -n "$namespace" --timeout=300s
              if [ $? -eq 0 ]; then
                echo "Rollout completed successfully for $name"
              else
                echo "Rollout timeout or failed for $name"
                exit 1
              fi
            else
              echo "Failed to initiate rollout restart for $name"
              exit 1
            fi
          fi
        done <<< "$DEPLOYMENTS"
        echo "All deployments restarted successfully."
      EOT
    }
  ]
}

# StatefulSet Actions
resource "facets_tekton_action_kubernetes" "rollout_restart_statefulset" {
  count = local.enable_statefulset_actions
  name  = "rollout-restart-${local.spec_type}"

  facets_resource_name = var.instance_name
  facets_environment   = var.environment
  facets_resource      = var.instance

  description = "This task performs a rollout restart of Kubernetes statefulsets based on labels."
  steps = [
    {
      name  = "restart-statefulsets"
      image = "bitnamilegacy/kubectl:1.33.4"
      env = [
        {
          name  = "RESOURCE_TYPE"
          value = local.resource_type
        },
        {
          name  = "RESOURCE_NAME"
          value = local.resource_name
        },
        {
          name  = "NAMESPACE"
          value = local.namespace
        }
      ]
      script = <<-EOT
        #!/bin/bash
        set -e
        echo "Starting Kubernetes statefulset rollout restart workflow..."
        echo "Resource Type: $RESOURCE_TYPE"
        echo "Resource Name: $RESOURCE_NAME"

        # Define label selector
        LABEL_SELECTOR="resourceType=$RESOURCE_TYPE,resourceName=$RESOURCE_NAME"
        echo "Label selector: $LABEL_SELECTOR"

        # Find statefulsets with matching labels
        STATEFULSETS=$(kubectl get statefulsets -n $NAMESPACE -l "$LABEL_SELECTOR" -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}')

        if [ -z "$STATEFULSETS" ]; then
          echo "No statefulsets found with labels: $LABEL_SELECTOR"
          exit 0
        fi

        echo "Found statefulsets:"
        echo "$STATEFULSETS"

        echo "Performing rollout restart for statefulsets..."
        while IFS= read -r statefulset; do
          if [ -n "$statefulset" ]; then
            namespace=$NAMESPACE
            name=$(echo "$statefulset" | cut -d'/' -f2)
            echo "Restarting statefulset: $name in namespace: $namespace"

            kubectl rollout restart statefulset "$name" -n "$namespace"
            if [ $? -eq 0 ]; then
              echo "Rollout restart initiated for $name"
              echo "Waiting for rollout to complete..."
              kubectl rollout status statefulset "$name" -n "$namespace" --timeout=300s
              if [ $? -eq 0 ]; then
                echo "Rollout completed successfully for $name"
              else
                echo "Rollout timeout or failed for $name"
                exit 1
              fi
            else
              echo "Failed to initiate rollout restart for $name"
              exit 1
            fi
          fi
        done <<< "$STATEFULSETS"
        echo "All statefulsets restarted successfully."
      EOT
    }
  ]
}

# Scale actions: the control plane runs these itself, unattended, during SCALE_DOWN and
# SCALE_UP releases of a CRD-driven environment. Unlike the actions above they get no
# kubeconfig from the control plane, so the first step of each writes one for this
# cluster from the credentials below into /workspace, which every step of a Task shares.
locals {
  scale_kubeconfig = "/workspace/.kube/config"

  scale_env = {
    KUBECONFIG    = local.scale_kubeconfig
    RESOURCE_TYPE = local.resource_type
    RESOURCE_NAME = local.resource_name
    NAMESPACE     = local.namespace
  }

  scale_down_script = <<-EOT
    #!/bin/bash
    set -euo pipefail
    SELECTOR="resourceType=$RESOURCE_TYPE,resourceName=$RESOURCE_NAME"
    NAMES=$(kubectl get "$KIND" -n "$NAMESPACE" -l "$SELECTOR" -o jsonpath='{.items[*].metadata.name}')
    if [ -z "$NAMES" ]; then
      echo "No $KIND found with labels: $SELECTOR"
      exit 0
    fi

    for NAME in $NAMES; do
      REPLICAS=$(kubectl get "$KIND" "$NAME" -n "$NAMESPACE" -o jsonpath='{.spec.replicas}')
      # A retry after a partial failure sees 0 here; recording it would lose the real count.
      if [ "$${REPLICAS:-0}" -gt 0 ]; then
        kubectl annotate "$KIND" "$NAME" -n "$NAMESPACE" --overwrite "workflow.facets.cloud/original-replicas=$REPLICAS"
        echo "Recorded $REPLICAS replicas for $KIND/$NAME"
      fi
      kubectl scale "$KIND" "$NAME" -n "$NAMESPACE" --replicas=0
    done
    echo "All $KIND scaled down."
  EOT

  scale_up_script = <<-EOT
    #!/bin/bash
    set -euo pipefail
    SELECTOR="resourceType=$RESOURCE_TYPE,resourceName=$RESOURCE_NAME"
    NAMES=$(kubectl get "$KIND" -n "$NAMESPACE" -l "$SELECTOR" -o jsonpath='{.items[*].metadata.name}')
    if [ -z "$NAMES" ]; then
      echo "No $KIND found with labels: $SELECTOR"
      exit 0
    fi

    for NAME in $NAMES; do
      ORIGINAL=$(kubectl get "$KIND" "$NAME" -n "$NAMESPACE" -o jsonpath='{.metadata.annotations.workflow\.facets\.cloud/original-replicas}')
      # Never scaled down, or already restored by an earlier run: leave it as it is.
      if [ -z "$ORIGINAL" ]; then
        echo "No recorded replica count for $KIND/$NAME, leaving it unchanged"
        continue
      fi
      # A 0 recorded by older actions, or anything unparsable, is not the count to restore.
      if ! [[ "$ORIGINAL" =~ ^[0-9]+$ ]] || [ "$ORIGINAL" -le 0 ]; then
        echo "Recorded count for $KIND/$NAME is $ORIGINAL; not restoring" >&2
        continue
      fi
      kubectl scale "$KIND" "$NAME" -n "$NAMESPACE" --replicas="$ORIGINAL"
      # Removed only after the scale, so a failed run keeps the count for the retry.
      kubectl annotate "$KIND" "$NAME" -n "$NAMESPACE" "workflow.facets.cloud/original-replicas-"
      echo "Restored $KIND/$NAME to $ORIGINAL replicas"
    done
    echo "All $KIND scaled up."
  EOT
}

resource "facets_scale_actions" "deployment" {
  count = local.enable_deployment_actions
  name  = local.spec_type

  facets_resource_name = var.instance_name
  facets_environment   = var.environment
  facets_resource      = var.instance
  credentials          = local.scale_credentials

  scale_down = {
    name        = "scale-down-${local.spec_type}"
    description = "Scales the service's deployments to 0 replicas, recording the previous count."
    steps = [
      local.scale_kubeconfig_step,
      {
        name   = "scale-down-deployments"
        image  = "bitnamilegacy/kubectl:1.33.4"
        env    = merge(local.scale_env, { KIND = "deployment" })
        script = local.scale_down_script
      }
    ]
  }

  scale_up = {
    name        = "scale-up-${local.spec_type}"
    description = "Restores the service's deployments to the replica count recorded at scale-down."
    steps = [
      local.scale_kubeconfig_step,
      {
        name   = "scale-up-deployments"
        image  = "bitnamilegacy/kubectl:1.33.4"
        env    = merge(local.scale_env, { KIND = "deployment" })
        script = local.scale_up_script
      }
    ]
  }
}

resource "facets_scale_actions" "statefulset" {
  count = local.enable_statefulset_actions
  name  = local.spec_type

  facets_resource_name = var.instance_name
  facets_environment   = var.environment
  facets_resource      = var.instance
  credentials          = local.scale_credentials

  scale_down = {
    name        = "scale-down-${local.spec_type}"
    description = "Scales the service's statefulsets to 0 replicas, recording the previous count."
    steps = [
      local.scale_kubeconfig_step,
      {
        name   = "scale-down-statefulsets"
        image  = "bitnamilegacy/kubectl:1.33.4"
        env    = merge(local.scale_env, { KIND = "statefulset" })
        script = local.scale_down_script
      }
    ]
  }

  scale_up = {
    name        = "scale-up-${local.spec_type}"
    description = "Restores the service's statefulsets to the replica count recorded at scale-down."
    steps = [
      local.scale_kubeconfig_step,
      {
        name   = "scale-up-statefulsets"
        image  = "bitnamilegacy/kubectl:1.33.4"
        env    = merge(local.scale_env, { KIND = "statefulset" })
        script = local.scale_up_script
      }
    ]
  }
}

# Cluster access for the scale actions. The step gets an access token from the cloud
# account's credential (a key or a workload identity federation config) or, for an account
# linked by impersonation, by impersonating the account's service account with the pod's
# own GKE metadata-server identity. It then writes a short-lived token kubeconfig. Values the
# module marks secret travel in credentials, so they reach the pod from a Secret, never the
# Task spec.
locals {
  # The cluster's fields arrive under attributes from its default output, or flat from its
  # "attributes" output, depending on how the blueprint wires this input. Its kubernetes
  # interface carries them too, so it is the fallback. "" when no source has a value.
  scale_k8s_interface = try(var.inputs.kubernetes_details.interfaces.kubernetes, {})
  # Each field of the cluster mapped to its key in the kubernetes interface.
  scale_cluster_fields = {
    cluster_endpoint       = "host"
    cluster_ca_certificate = "cluster_ca_certificate"
  }
  scale_cluster = { for field, interface_key in local.scale_cluster_fields : field => try(coalesce(
    try(var.inputs.kubernetes_details.attributes[field], null),
    var.inputs.kubernetes_details[field],
    try(local.scale_k8s_interface[interface_key], null),
  ), "") }

  # The provider rejects null values; the step reports what is missing instead.
  # credentials is null for an account linked by impersonation.
  scale_credentials = { for k, v in {
    GOOGLE_CREDENTIALS = lookup(local.cloud_account_attributes, "credentials", null)
    K8S_CA             = local.scale_cluster.cluster_ca_certificate
  } : k => v == null ? "" : v }

  scale_impersonate_sa = lookup(local.cloud_account_attributes, "impersonate_service_account", null)

  scale_kubeconfig_step = {
    name  = "kubeconfig"
    image = "google/cloud-sdk:595.0.0-slim"
    env = {
      KUBECONFIG                  = local.scale_kubeconfig
      IMPERSONATE_SERVICE_ACCOUNT = local.scale_impersonate_sa == null ? "" : local.scale_impersonate_sa
      K8S_HOST                    = local.scale_cluster.cluster_endpoint
    }
    script = <<-EOT
      #!/bin/bash
      set -euo pipefail
      : "$${K8S_HOST:?missing cluster endpoint}" "$${K8S_CA:?missing cluster CA certificate}"
      if [ -n "$GOOGLE_CREDENTIALS" ]; then
        CRED_FILE=$(mktemp)
        trap 'rm -f "$CRED_FILE"' EXIT
        printf '%s' "$GOOGLE_CREDENTIALS" > "$CRED_FILE"
        gcloud auth login --cred-file="$CRED_FILE" --quiet
        TOKEN=$(gcloud auth print-access-token)
      elif [ -n "$IMPERSONATE_SERVICE_ACCOUNT" ]; then
        TOKEN=$(gcloud auth print-access-token --impersonate-service-account="$IMPERSONATE_SERVICE_ACCOUNT")
      else
        echo "The GCP cloud account has neither a credential nor a service account to impersonate" >&2
        exit 1
      fi

      # Readable by the scale step's non-root kubectl image; the pod is gone after the run.
      mkdir -p "$(dirname "$KUBECONFIG")"
      cat > "$KUBECONFIG" <<KUBECONFIG_EOF
      apiVersion: v1
      kind: Config
      clusters:
      - name: target
        cluster:
          server: $K8S_HOST
          certificate-authority-data: $(printf '%s' "$K8S_CA" | base64 | tr -d '\n')
      users:
      - name: target
        user:
          token: $TOKEN
      contexts:
      - name: target
        context:
          cluster: target
          user: target
      current-context: target
      KUBECONFIG_EOF
      echo "Wrote kubeconfig for $K8S_HOST"
    EOT
  }
}
