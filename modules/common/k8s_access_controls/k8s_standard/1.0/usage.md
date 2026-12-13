# k8s_access_controls / k8s_standard

## Select when
- You need Kubernetes RBAC Roles (namespaced) or ClusterRoles defined as part of the blueprint, for example a read-only role for a team or a role a service account binds to.
- It creates roles only, no RoleBindings or ClusterRoleBindings; bind them elsewhere.

## Common overrides
- `spec.roles`: keyed by role name; each has `rules` (keyed entries with `api_groups`, `resources`, `verbs`, optional `resource_names`) and optional `metadata.namespace` (default: environment namespace).
- `spec.cluster_roles`: same shape, cluster-wide, plus `non_resource_urls` in rules.

## Constraints & gotchas
- The schema says default roles (`cc-read-role`, `cc-debug-role`) and default cluster roles are created automatically, but no Terraform here creates them; only the roles you list exist.
- Role and ClusterRole names are the map keys, used as-is. ClusterRoles are cluster-wide, so the same key in two environments on one cluster collides.
- In `spec.roles` rules, `api_groups` and `resources` are required by the Terraform; use `[""]` for the core API group.
- The output has no attributes.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
