# Lab 2: Container escapes and image hardening (Trivy)

## Attack (Before)
The `system-monitor-deployment` used privileged access and mounted the host filesystem into `/host-system` (plus `hostPID: true` and `hostIPC: true`). From inside the pod (`uid=0`), running `chroot /host-system` exposed the `k8s-goat` node's files, credentials, configurations, and control-plane processes (`etcd`, `kube-apiserver`, `kubelet`), giving root-level control of the host.

## Trivy comparison
- Manifest scan (`trivy config --severity HIGH,CRITICAL`): `6 HIGH` (`02-privileged-pod.yaml`) → `0 HIGH/CRITICAL` (`02-hardened-pod.yaml`).
- Image scan (`trivy image --severity HIGH,CRITICAL`): `12 HIGH` (`madhuakula/k8s-goat-system-monitor`) → `0 HIGH/CRITICAL` (`cgr.dev/chainguard/busybox@sha256:582144840f2aa2fb7462e7e9c9cd61850bf2d1fd2f2b5c4a1f96728e02617f79`).

## Hardening (After)
- `privileged: false` – prevents privileged container access.
- `allowPrivilegeEscalation: false` – blocks privilege escalation.
- `readOnlyRootFilesystem: true` – prevents filesystem modifications.
- `runAsNonRoot: true` (`uid=10001`) – prevents running as root.
- Dropped `ALL` Linux capabilities – removes unnecessary privileges (`chroot` denied).
- Removed `hostPath` mounts and disabled `hostPID`/`hostIPC` – prevents direct host filesystem and process access.
- `SHA256` image digest – guarantees a specific immutable image version, unlike `:latest`, which can change and introduce unreviewed or malicious code.

## Evidence
- `evidence/02-escape-before.txt`
- `evidence/02-escape-after.txt`
