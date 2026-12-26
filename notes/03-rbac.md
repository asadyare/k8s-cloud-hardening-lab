# Lab 3: Kubernetes RBAC and service account least privilege

## Audit and Attack (Before)
- `kube-system:superadmin` was bound to `cluster-admin` (`*.*` / `[*]`) across the whole cluster.
- `big-monolith:big-monolith-sa` was bound to `Role/secret-reader` with `resources: ["*"]` and verbs `get, list, watch`. Using its auto-mounted ServiceAccount JWT from inside `hunger-check-deployment`, a `curl` call to `kube-apiserver` dumped `vaultapikey` and `webhookapikey`.

## Role vs ClusterRole
- `Role`/`RoleBinding`: Grant permissions within a specific namespace.
- `ClusterRole`/`ClusterRoleBinding`: Grant permissions across the cluster, or define reusable permissions that can be bound within a single namespace via a `RoleBinding`.
- `resources: ["*"]` in `secret-reader` was dangerous because it granted access to all resource types, exposing secrets, credentials, and sensitive configuration.

## Hardening and Re-attack (After)
- Replaced wildcard `resources: ["*"]` with `resources: ["configmaps"]`, `resourceNames: ["app-config"]`, `verbs: ["get"]`.
- Set `automountServiceAccountToken: false`: prevents Kubernetes from automatically mounting API credentials into pods that don't need them, reducing the risk of attackers stealing tokens through a compromised container to access the Kubernetes API.
- Trivy config scan: `1 CRITICAL` (`03-overprivileged-rbac.yaml`) → `0 HIGH/CRITICAL` (`03-least-privilege-rbac.yaml`).
- Re-attack from `hunger-check-deployment`: `403 Forbidden` (saved in `evidence/03-rbac-after.txt`).
