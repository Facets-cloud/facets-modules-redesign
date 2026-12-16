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
echo "rendered pull secret for $REGISTRY"
