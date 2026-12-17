# Runs in the aws-cli init container. The aws CLI exchanges the projected
# token (AWS_WEB_IDENTITY_TOKEN_FILE) for AWS_ROLE_ARN credentials itself.
# Any failure exits non-zero, so the kubectl container never runs and the
# existing pull secret stays untouched.
set -eu
umask 077
PASSWORD="$(aws ecr get-login-password --region "$AWS_REGION")"
[ -n "$PASSWORD" ]
AUTH="$(printf 'AWS:%s' "$PASSWORD" | base64 -w0)"
CONFIG="$(printf '{"auths":{"%s":{"username":"AWS","password":"%s","auth":"%s"}}}' "$REGISTRY" "$PASSWORD" "$AUTH" | base64 -w0)"
printf '%s' "$SECRET_MANIFEST" | sed "s|__DOCKERCONFIGJSON__|$CONFIG|g" > /work/secrets.yaml
# The API token is mounted off the default path (the Terraform provider drops
# mounts at /var/run/secrets/kubernetes.io/serviceaccount, causing plan drift),
# so kubectl gets an explicit in-cluster kubeconfig.
cat > /work/kubeconfig <<EOF
apiVersion: v1
kind: Config
clusters:
- name: in-cluster
  cluster:
    server: https://kubernetes.default.svc
    certificate-authority: /var/run/secrets/kube-api/ca.crt
users:
- name: puller
  user:
    tokenFile: /var/run/secrets/kube-api/token
contexts:
- name: in-cluster
  context: {cluster: in-cluster, user: puller}
current-context: in-cluster
EOF
echo "rendered pull secret for $REGISTRY"
