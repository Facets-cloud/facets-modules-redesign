# aws_secret_manager / standard

## Select when
- An application needs a secret in AWS Secrets Manager holding key-value pairs, optionally with a resource policy, a customer-managed KMS key and Lambda rotation.
- For a Kubernetes Secret inside the cluster use `kubernetes_secret/k8s_standard`.

## Common overrides
- `spec.secrets`: key-value pairs, stored together as one JSON object in the secret value.
- `spec.kms_key_id`: a customer-managed key (for example from `aws_kms/standard`); empty uses `aws/secretsmanager`.
- `spec.override_default_name` with `spec.override_name`: use a fixed secret name instead of the generated one.
- `spec.rotation`: `enabled`, `lambda_arn` and `rotation_rules` for automatic rotation.

## Constraints & gotchas
- The secret has `prevent_destroy`: while the resource stays enabled, a change that replaces it fails the apply.
- Disabling or deleting the resource destroys the secret (AWS keeps it for `spec.recovery_window_in_days`, 30 days if unset): the resource leaves the configuration, so `prevent_destroy` does not stop the release. Copy the value and move consumers off first. Order: disable the consumers and the resource → release → verify → delete.
- The name is fixed at creation (`ignore_changes = [name]`): changing `spec.override_name` or `spec.override_default_name` later has no effect.
- The generated name adds a random one-character suffix, so it is not predictable; read `secret_name` or `secret_arn` from the output.
- Every apply writes `spec.secrets` back as the current value. With rotation on, the next release overwrites the rotated value.
- Rotation is created only when `spec.rotation.enabled` is true and `spec.rotation.lambda_arn` is set; enabled without a Lambda does nothing.
- `spec.policy` is set both on the secret and through a separate secret policy resource.
- Tags come from the resource's `metadata.tags`, not from the spec.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
