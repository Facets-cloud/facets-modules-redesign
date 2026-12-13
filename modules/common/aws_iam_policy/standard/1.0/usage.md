# aws_iam_policy / standard

## Select when
- You need a customer-managed IAM policy in the environment's AWS account, typically to attach to a role from `aws_iam_role/standard` or a service's IRSA role.

## Common overrides
- `spec.name`: required, the exact IAM policy name (not prefixed or suffixed). Use a name unique in the account, for example including the environment.
- `spec.policy`: required, the policy document written as YAML (`Version`, `Statement`); it is converted to JSON.
- `spec.aws_iam_policy.path` (default `/`) and `spec.aws_iam_policy.description`.

## Constraints & gotchas
- Changing `spec.name` after creation does nothing (`ignore_changes = [name]`); to rename, create a new resource.
- Changing `spec.aws_iam_policy.path` or `spec.aws_iam_policy.description` replaces the policy, which briefly detaches it from every role it is attached to.
- IAM policy names are account-wide; the same `spec.name` in two environments of one account fails with EntityAlreadyExists.
- The document is not validated before apply; a malformed statement fails at the AWS API (MalformedPolicyDocument).

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
