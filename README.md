# Kubernetes & AWS Cloud Hardening Lab

[![security](https://github.com/asadyare/k8s-cloud-hardening-lab/actions/workflows/security.yml/badge.svg)](https://github.com/asadyare/k8s-cloud-hardening-lab/actions/workflows/security.yml)

> **Lab-only warning:** Every exploit in this repo was run strictly against a disposable local Minikube cluster (`k8s-goat`) running Kubernetes Goat on `127.0.0.1`. Never deploy intentionally vulnerable manifests to shared or internet-facing clusters.

## Attack vs Hardening Matrix

| Lab | Weakness exploited (Before) | Hardening control (After) | Proof |
|---|---|---|---|
| 1. Cluster setup | Flat local Minikube + Calico cluster with Kubernetes Goat | Bound dashboard to `127.0.0.1` only; mapped control plane | `notes/01-setup.md` |
| 2. Container escape | `privileged: true`, `hostPath: /`, `hostPID/IPC`, 12 HIGH CVEs | Non-root `uid=10001`, read-only rootfs, drop `ALL`, SHA256-pinned Chainguard image (0 HIGH/CRIT) | `evidence/02-escape-before.txt`, `02-escape-after.txt` |
| 3. Kubernetes RBAC | `cluster-admin` SA & wildcard `resources: ["*"]` dumped secrets | Namespace-scoped `Role` (`configmaps/app-config` `get`), `automountServiceAccountToken: false` → `403 Forbidden` | `evidence/03-rbac-after.txt` |
| 4. Secrets management | Base64 K8s Secret, plaintext `env`, secret left in Docker image layer | AWS Secrets Manager + IRSA + External Secrets Operator (zero secrets in Git) | `evidence/04-secrets-before.txt` |
| 5. Network boundaries | Flat K8s network (`big-monolith` → `default` `200 OK`) | Calico `default-deny-ingress` + explicit allow → timeout (`exit 28`), mapped to AWS VPC | `evidence/05-network-before.txt`, `05-network-after.txt` |
| 6. AWS IAM & Terraform | Wildcard IAM `*/*`, public S3, `0.0.0.0/0` SG, unencrypted EBS (`8` Trivy fails) | Least-privilege IAM, S3 Public Access Block + KMS, SG-to-SG Postgres, encrypted EBS (`0` HIGH/CRIT) | `evidence/06-terraform-trivy.txt` |
| 7. CI policy gate | Unchecked manifest/IaC regressions | SHA-pinned GitHub Actions (Trivy, Checkov, Gitleaks) + `protect-main` ruleset | `notes/07-ci-gate.md` |

## Repo Structure

- `k8s/vulnerable/` & `k8s/hardened/` — Side-by-side Kubernetes manifests
- `terraform/vulnerable/` & `terraform/hardened/` — Side-by-side AWS Terraform configs
- `notes/` — Lab write-ups in my own words
- `evidence/` — Redacted before/after command outputs and scanner results
- `.github/workflows/security.yml` — SHA-pinned CI policy gate
