# Lab 7: CI policy gate and branch protection

## Security workflow
- `.github/workflows/security.yml` runs four required jobs on pushes and pull requests targeting `main`:
  - `trivy-k8s`: scans `k8s/hardened` for `HIGH` and `CRITICAL` Kubernetes misconfigurations.
  - `trivy-terraform`: scans `terraform/hardened` for `HIGH` and `CRITICAL` Terraform misconfigurations.
  - `checkov`: runs Checkov policy checks against `terraform/hardened`.
  - `gitleaks`: scans repository commits for hardcoded secrets.
- Every GitHub Action (`actions/checkout`, `aquasecurity/trivy-action`, `bridgecrewio/checkov-action`, `gitleaks/gitleaks-action`) is pinned to a full commit SHA with its version tag in a comment to prevent mutable-tag supply-chain tampering, and all checks fail closed without `|| true`.

## Fixing real CI findings
- The first CI run passed Trivy (`trivy-k8s` and `trivy-terraform`), flagged 7 Checkov findings, and hit a Gitleaks root-commit edge case.
- Fixed the real security gaps in `terraform/hardened/main.tf` by adding an explicit KMS key policy (`CKV2_AWS_64`) and an S3 lifecycle configuration (`CKV2_AWS_61`), and documented inline `#checkov:skip=` justifications for four checks that do not apply to a standalone lab (`CKV2_AWS_5`, `CKV_AWS_144`, `CKV_AWS_18`, `CKV2_AWS_62`).
- After the fixes, all four checks passed on `main` (`c1464eb`) in 26s.

## Branch protection and blocked-PR proof
- Enabled an active `protect-main` ruleset on `main` with an empty bypass list, requiring a pull request and all four status checks (`trivy-k8s`, `trivy-terraform`, `checkov`, `gitleaks`) before merge.
- Opened a test PR from `break/privileged-pod` (`38210da`) that re-introduced a privileged container under `k8s/hardened/`.
- `security / trivy-k8s` failed as a required check while `checkov` and `gitleaks` passed, and GitHub disabled **Merge pull request**, proving the gate blocks insecure regressions automatically.

## Why this matters
Hardening a cluster or Terraform module once does not stop configuration drift. Pairing SHA-pinned, fail-closed security scanners with branch protection ensures vulnerable manifests, misconfigured IaC, or leaked secrets cannot silently return to `main`.
