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

# Cluster access for the scale actions. The step assumes the cloud account's role from the
# pod's own AWS identity (IRSA on the Tekton service account), the same role the release pod
# uses for this cluster, and writes a short-lived token kubeconfig. Values the module marks
# secret travel in credentials, so they reach the pod from a Secret, never the Task spec.
locals {
  # The cluster's kubernetes interface also carries the host and CA; attributes win when set.
  scale_k8s_interface = try(var.inputs.kubernetes_details.interfaces.kubernetes, {})
  scale_k8s_host = try(coalesce(
    try(var.inputs.kubernetes_details.attributes.cluster_endpoint, null),
    try(local.scale_k8s_interface.host, null),
  ), "")
  scale_k8s_ca = try(coalesce(
    try(var.inputs.kubernetes_details.attributes.cluster_ca_certificate, null),
    try(local.scale_k8s_interface.cluster_ca_certificate, null),
  ), "")

  # The provider rejects null values; the step reports what is missing instead.
  scale_credentials = { for k, v in {
    TARGET_ROLE_ARN    = var.inputs.cloud_account.attributes.aws_iam_role
    TARGET_EXTERNAL_ID = var.inputs.cloud_account.attributes.external_id
    K8S_CA             = local.scale_k8s_ca
  } : k => v == null ? "" : v }

  scale_kubeconfig_step = {
    name  = "kubeconfig"
    image = "amazon/aws-cli:2.43.5"
    env = { for k, v in {
      KUBECONFIG     = local.scale_kubeconfig
      CLUSTER_NAME   = try(var.inputs.kubernetes_details.attributes.cluster_name, null)
      CLUSTER_REGION = var.inputs.cloud_account.attributes.aws_region
      K8S_HOST       = local.scale_k8s_host
    } : k => v == null ? "" : v }
    script = <<-EOT
      #!/bin/bash
      set -euo pipefail
      : "$${K8S_HOST:?missing cluster endpoint}" "$${K8S_CA:?missing cluster CA certificate}"
      : "$${TARGET_ROLE_ARN:?missing cloud account role}" "$${CLUSTER_NAME:?missing cluster name}" "$${CLUSTER_REGION:?missing cluster region}"
      # The pod sets no AWS region, and the STS call fails without one.
      export AWS_DEFAULT_REGION="$${AWS_DEFAULT_REGION:-$CLUSTER_REGION}"
      CREDS=$(aws sts assume-role --role-arn "$TARGET_ROLE_ARN" \
        $${TARGET_EXTERNAL_ID:+--external-id "$TARGET_EXTERNAL_ID"} \
        --role-session-name facets-scale \
        --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken]' --output text)
      read -r AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN <<< "$CREDS"
      export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
      TOKEN=$(aws eks get-token --cluster-name "$CLUSTER_NAME" --region "$CLUSTER_REGION" \
        --query status.token --output text)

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
      echo "Wrote kubeconfig for cluster $CLUSTER_NAME"
    EOT
  }
}
