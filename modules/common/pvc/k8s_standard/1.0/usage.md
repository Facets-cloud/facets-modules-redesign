# pvc / k8s_standard

## Select when
- A workload needs a standalone PersistentVolumeClaim, created in the environment namespace and kept independent of any one Deployment or StatefulSet.
- Datastore and operator modules create their own volumes; use this one only for volumes a service mounts itself.

## Common overrides
- `spec.size.volume`: requested size (default 5Gi).
- `spec.storage_class_name`: empty uses the cluster's default StorageClass.
- `spec.access_modes`: `ReadWriteMany` needs a StorageClass that supports it (for example EFS or Filestore); block-storage classes only support `ReadWriteOnce`.

## Constraints & gotchas
- The PVC always goes into the environment namespace; there is no namespace field.
- Shrinking `spec.size.volume` is not possible, and growing it needs a StorageClass with volume expansion.
- The PVC name is generated from the resource name (`<name>-pvc`); read it from the output's `pvc_name`.

## Changelog
### 1.0 · 2026-12-11 — Changelog starts here
- **Change:** Baseline; earlier history is in git.
- **Why:** Changelog introduced.
