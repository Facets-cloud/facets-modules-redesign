# Artifactories Module (1.1, keyless ECR)

## Overview

Keeps ECR image pull secrets in a Kubernetes cluster **without any stored AWS keys**.
Use it for clusters outside AWS (GKE, AKS, any other Kubernetes) that pull from ECR.

Unlike 1.0, this version does not read `deploymentcontext.json` and never handles AWS
access keys. Each cluster gets its own pull role in the registry account. The role trusts
the cluster's OIDC issuer, and the module exchanges a projected ServiceAccount token for
short-lived credentials (`AssumeRoleWithWebIdentity`).

The output (`@facets/artifactories`: `registry_secrets_list`, `registry_secret_objects`)
has the same shape as 1.0, so consumers such as service and ingress keep working.

> **EKS needs none of this.** An EKS cluster in the same or another AWS account pulls through
> its node role. Grant that role pull access with an ECR repository policy, and attach the
> AmazonEC2ContainerRegistryReadOnly policy (or equivalent) to the node role. No refresher
> and no pull secret are needed.

## What it creates

```mermaid
flowchart LR
  CJ[CronJob / initial Job<br/>environment namespace] -->|projected SA token<br/>aud sts.amazonaws.com| STS[AWS STS<br/>AssumeRoleWithWebIdentity]
  STS --> ECR[ecr:GetAuthorizationToken]
  ECR -->|token| CJ
  CJ -->|server-side apply| S[dockerconfigjson Secret<br/>target namespaces]
```

- ServiceAccount `registry-puller-<resource name>` in the environment namespace. It is
  per instance, so environments sharing a cluster (dependent or ephemeral environments)
  never collide as long as they use different namespaces. The pull role's trust policy pins it as
  `system:serviceaccount:<environment namespace>:registry-puller-<resource name>`
  (underscores in the resource name become `-`).
- One Role and RoleBinding (`registry-puller-<resource name>-<environment namespace>`) per
  target namespace. They allow `create` on secrets, plus `get` and `patch` on the named
  pull secrets only. Nothing is granted cluster-wide, and there is no `list` or `delete`.
- **Security note:** the ServiceAccount lives in the application (environment) namespace.
  Anyone who can create pods there can run a pod as `registry-puller-<resource name>`. That
  pod can create secrets in every target namespace, and get/patch the module's pull
  secrets there. It can also assume the pull role, which can only read ECR. Limit pod-create
  rights in the environment namespace, and keep `namespaces` short.
- **One environment per namespace.** Environments that share a cluster must use different
  namespaces. Nothing in this module (or in 1.0, whose secret and CronJob names also leave
  out the environment) stops two environments in the same namespace from overwriting each
  other's objects.
- Per registry:
  - a CronJob, every `refresh_interval_hours` (default 4, at most 11; ECR tokens last 12h)
  - a Job that runs once at install, so pulls work before the first scheduled run. The
    release fails if the pull role is not usable yet.
- Pods tolerate the node pool's taints, or every taint when no node pool is given (same
  default as 1.0), so they schedule on clusters with only tainted pools.

Each run works in two steps, and the existing secret changes only if the run succeeds:

1. **`ecr-login` init container** (`public.ecr.aws/aws-cli/aws-cli`): runs
   `aws ecr get-login-password` with the projected token and renders the Secret manifests
   into a memory-backed `emptyDir`.
2. **`apply-secret` container** (`registry.k8s.io/kubectl`): runs
   `kubectl apply --server-side`.

If step 1 fails, step 2 never runs. Secrets are never deleted.

### Images

Both images are official and pinned by multi-arch digest. Neither image has both tools: the
AWS CLI image has no kubectl, and the kubectl image has no shell. Splitting the work across
an init container and a main container avoids third-party images. It also means only the
kubectl container mounts a Kubernetes API token, and only the AWS CLI container mounts the
STS token. Both containers run as non-root with a read-only root filesystem and drop all
capabilities.

## Spec

| Field | Required | Default | Notes |
|---|---|---|---|
| `copy_to_all_namespaces` | no | `false` | Also write each secret to `default` labelled `secret-copier=yes` (see below). |
| `include_non_ecr_registries` | no | `false` | Keep 1.0's key-based non-ECR pull secrets (see Migrating). |
| `non_ecr_registry_names` | no | `[]` (all) | Non-ECR registries to include when the flag is on. |
| `additional_pull_secrets` | no | `[]` | Names of existing `kubernetes.io/dockerconfigjson` secrets passed through to the output. |
| `registries.<key>.registry` | yes | | e.g. `111122223333.dkr.ecr.us-east-1.amazonaws.com` |
| `registries.<key>.role_arn` | yes | | Pull role for this cluster (below). |
| `registries.<key>.region` | no | from `registry` | |
| `registries.<key>.namespaces` | no | environment namespace | Each namespace must exist. |
| `registries.<key>.refresh_interval_hours` | no | `4` | 1 to 11. |

### Namespace coverage

The secret exists only in the namespaces you list (default: the environment namespace).
A service in any other namespace that references it gets `ImagePullBackOff`.

`copy_to_all_namespaces: true` also writes each secret to `default` with the label
`secret-copier=yes`, and adds `default` to the Role scope. An existing
**facets-secret-copier** (helm chart `secret-copier` 1.0.2, installed only on legacy
facets-iac clusters) then replicates it into every namespace, including new ones.

- This module does **not** install the copier. Without it, the flag only adds the
  secret to `default`.
- Security trade-off: the copier holds cluster-wide `secrets:*` RBAC. Prefer explicit
  `namespaces` where you can.
- Secret names do not include the environment, so turn the flag on in only one
  environment per cluster.

### Install-time Job

The initial Job runs with `wait_for_completion` and a 5 minute timeout. If the pull role
is not usable yet (missing OIDC provider, wrong trust policy, wrong ARN), the release
blocks for up to 5 minutes and then fails. Create the role before the first release.

## Setting up the pull role (one per cluster)

### 1. Find the cluster's OIDC issuer

- Any cluster:

  ```sh
  kubectl get --raw /.well-known/openid-configuration | jq -r .issuer
  ```

- GKE: `https://container.googleapis.com/v1/projects/<project>/locations/<location>/clusters/<cluster>`.
  The issuer is public.
- AKS: enable the OIDC issuer, then read it with
  `az aks show -g <rg> -n <cluster> --query oidcIssuerProfile.issuerUrl -o tsv`.
- Other clusters: the issuer's `/.well-known/openid-configuration` and JWKS must be
  reachable from AWS over public HTTPS. For self-managed clusters this means setting
  `--service-account-issuer` and publishing the discovery documents.

### 2. Create the IAM OIDC provider in the registry account

Do this once per issuer:

```sh
aws iam create-open-id-connect-provider --url <issuer> --client-id-list sts.amazonaws.com
```

### 3. Create the pull role

The trust policy below uses `<issuer-host-and-path>`, which is the issuer without `https://`:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": { "Federated": "arn:aws:iam::<registry-account>:oidc-provider/<issuer-host-and-path>" },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "<issuer-host-and-path>:sub": "system:serviceaccount:<environment namespace>:registry-puller-<resource name>",
        "<issuer-host-and-path>:aud": "sts.amazonaws.com"
      }
    }
  }]
}
```

Permissions policy. `ecr:GetAuthorizationToken` only accepts `*`. Scope the read actions to
the repositories this cluster pulls:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Action": "ecr:GetAuthorizationToken", "Resource": "*" },
    {
      "Effect": "Allow",
      "Action": ["ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer", "ecr:BatchCheckLayerAvailability"],
      "Resource": "arn:aws:ecr:<region>:<registry-account>:repository/<repo-or-prefix>*"
    }
  ]
}
```

Put the role ARN in `role_arn`. Several environments on one cluster can share one pull
role: list each environment's subject in the `sub` condition (`StringEquals` accepts a list).

## Migrating from 1.0

1. **Use the 1.0 registry name as the 1.1 key.** The secret name is derived from the
   resource name and the key, so `registries.<1.0 registry name>` keeps the same secret
   name. The 1.0 ECR secret is overwritten in place (server-side apply with
   `--force-conflicts`), and workloads keep their `imagePullSecrets`.
2. **Non-ECR registries (Docker Hub, GAR, ACR, ...).** Services take one artifactories
   input, so these must stay in this module. Set `include_non_ecr_registries: true` and,
   to mirror a 1.0 `include_all: false` list, `non_ecr_registry_names`. 1.1 then creates
   those secrets with the same logic, names and Terraform addresses as 1.0, so the upgrade
   leaves them untouched. This is the only case where 1.1 reads `deploymentcontext.json`,
   and it ignores the ECR entries (and their keys) in it. Without the flag, the 1.0 non-ECR
   secrets are deleted on the switch. A non-ECR host in `registries` fails validation.
   Do not recreate them with the `kubernetes_secret` module: it creates `Opaque` secrets,
   which the kubelet ignores for image pulls.
3. **Keep the 1.0 namespace.** 1.0 ignores the environment namespace: with
   `metadata.namespace` unset it puts its CronJob, Job and secrets in `default`. 1.1
   defaults to the environment namespace. If the two differ, the upgrade replaces the
   CronJob and Job and destroys and recreates the non-ECR secrets in a new namespace,
   leaving a pull-secret gap. To upgrade in place, set `metadata.namespace` on the 1.1
   resource to the namespace 1.0 used (`default` unless 1.0 had `metadata.namespace`
   set). The pull role's trust subject then uses that namespace. Check the plan before
   applying: the moved CronJob must show "updated in-place", not "must be replaced".
4. **Upgrade plan.** `moved` blocks map 1.0's CronJob and initial Job to their 1.1
   addresses, so the plan updates the CronJob in place and replaces the Job instead of
   failing with "already exists". 1.0's ServiceAccount, Role, RoleBinding and the config
   secret that held the AWS key are destroyed.
5. **After the move, clean up the key path:** delete the old IAM user and its access key
   that 1.0 used for this registry, and remove the key-based registry entry from the
   control plane.
