# Lab 4: Secrets management (K8s Secrets vs AWS Secrets Manager)

## Findings (Before)
- `goatvault` decoded directly with `base64 -d` and was exposed in plaintext via `K8S_GOAT_VAULT_KEY` in `env`.
- `docker history --no-trunc madhuakula/k8s-goat-hidden-in-layers` revealed `ADD secret.txt /root/secret.txt` in an earlier layer even though a later layer ran `rm -rf /root/secret.txt` (saved in `evidence/04-secrets-before.txt`).
- Trivy config scan: `3 HIGH` (`04-plaintext-secret-pod.yaml`) → `0 HIGH/CRITICAL` (`04-external-secret.yaml`).

## Why base64 and deleting files don't provide security
- Base64 is encoding, not encryption. Anyone with access can decode the Kubernetes Secret.
- Docker image layers are immutable. Running `rm -rf secret.txt` in a later layer hides the file but doesn't remove it from earlier layers.

## Hardened pattern: AWS Secrets Manager + IRSA + External Secrets Operator
- **AWS Secrets Manager:** Stores and encrypts secrets centrally.
- **IRSA:** Gives Kubernetes ServiceAccounts specific AWS IAM permissions without long-lived credentials.
- **External Secrets Operator:** Retrieves secrets from AWS and synchronises them into Kubernetes when needed.
- **Security benefit:** Least-privilege access, centralised secret rotation, and reduced credential exposure. A compromised pod has access only to the secrets its IAM role permits, rather than every hardcoded or Git-committed credential.
