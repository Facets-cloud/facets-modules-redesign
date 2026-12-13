# service / vm-rs

## Select when
- A workload runs on plain GCE VMs rather than Kubernetes and you want it modelled as a service: one VM per replica (`Deployment` for fungible replicas, `StatefulSet` for stable names and per-replica disks).
- Its main use is adopting hand-built VMs with a zero-change import; it also creates new VM fleets. Put a `load_balancer/gcp` in front for HTTP traffic.
- For containers, use `service/k8s` or `service/gcp`.

## Common overrides
- `spec.replicas_json` (override-only): one `{"zone": ...}` per replica; the array index is the ordinal and names derive as `<service>-<ordinal>`.
- `spec.machine_type`, `spec.boot_image`, `spec.boot_size_gb` and `spec.boot_disk_type`: the VM size and boot disk.
- `spec.data_volumes_json`: per-replica disks named `<replica>-<suffix>`; `spec.regional_disks_json` (override-only): regional replicated disks bound to a replica by name.
- `spec.imports` (override-only): pinned internal IPs and exact instance names, only to adopt existing VMs.
- `spec.metadata_json`, `spec.tags_json`, `spec.service_account_email` and `spec.service_account_scopes_json`: startup scripts, network tags and identity. Empty service account uses the project's default compute SA.
- `spec.shielded_enabled`: false for boot images that do not support Shielded VM.

## Constraints & gotchas
- Data disks (zonal and regional) have `prevent_destroy`; while the resource stays enabled, removing a volume or replica that owns one fails the apply.
- Disabling or deleting the resource destroys the VMs and every data disk: the resource leaves the configuration, so `prevent_destroy` does not stop the release. Snapshot the disks you need first. Order: disable the consumers and the resource → release → verify → delete.
- Metadata is applied only at create and ignored afterwards, so `spec.metadata_json` changes do not reach existing VMs. Boot image, boot disk size, CPU features and other provider-computed settings are also ignored after create.
- Removing a replica from the middle of `spec.replicas_json` shifts the ordinals of later replicas, which renames and recreates them.
- A replica in another region than the network's home region uses that region's `default` subnet.
- The `@facets/service` output is best effort: `namespace` and `selector_labels` have no Kubernetes meaning here; use `replica_names`, `internal_ips` and `self_links`.

## Decisions
### All instance metadata is ignored after create
- **Decision:** `metadata` (not only `ssh-keys`) is in `ignore_changes`.
- **Why:** hand-built VMs set metadata once, sometimes with plaintext secrets; a read-only import must not pull those into the blueprint (`main.tf` comment in the instance lifecycle).
- **Applies to:** `spec.metadata_json`

### VMs do not depend on their regional disks
- **Decision:** regional disks are attached by a constructed path with no `depends_on` from the VM.
- **Why:** an explicit dependency makes the VM import fail when the disks are imported in the same plan ("Cannot import to non-existent resource address") (`main.tf` comment on `google_compute_instance.vm`).
- **Applies to:** `spec.regional_disks_json`

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
