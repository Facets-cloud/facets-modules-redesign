# helm / k8s_git

## Select when
- You need to install a Helm chart that lives in a Git repository (GitHub, GitLab, Bitbucket) and is not published to a chart repository.
- For charts in a Helm or OCI repository use `helm/k8s_standard`.

## Common overrides
- `spec.git_owner` and `spec.git_repository`: required.
- `spec.git_ref`: branch, tag or commit (default `main`). Pin a tag or commit for repeatable releases.
- `spec.chart_path`: chart directory inside the repository; empty means the repository root.
- `spec.git_username` / `spec.git_token`: for private repositories. Store the token as a secret reference.
- `spec.values`, `spec.namespace`, `spec.release_name`, `spec.wait_config`.

## Constraints & gotchas
- The repository is cloned at plan time by `git_clone.sh` (external data source), so the release runner needs network access to the Git host.
- With a branch as `spec.git_ref`, every release deploys whatever the branch points to at that moment.
- The token is placed in the clone URL and so appears in Terraform state.
- The namespace is created if missing.
- Only HTTPS clone URLs are supported.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
