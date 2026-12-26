# Lab 6: AWS IAM least privilege and Terraform IaC scanning

## Trivy comparison
- `terraform/vulnerable/main.tf`: `8 failures (7 HIGH, 1 CRITICAL)` — wildcard IAM (`*/*`), public unencrypted S3 bucket, `0.0.0.0/0` SSH/PostgreSQL Security Group, unencrypted EBS volume.
- `terraform/hardened/main.tf`: `0 HIGH/CRITICAL` — least-privilege IAM policy scoped to one secret ARN, S3 Public Access Block + KMS encryption + versioning, Security Group allowing port 5432 only from `app_sg`, KMS-encrypted EBS with key rotation enabled.

## AWS IAM policy evaluation
- **Implicit deny:** Access is denied unless explicitly allowed.
- **Explicit allow:** Grants access if no overriding deny applies.
- **Explicit deny:** Always overrides an allow.
- **SCPs:** Set maximum permissions available to accounts in an AWS Organization.
- **Permission boundaries:** Set the maximum permissions an IAM identity can receive.

## Why scan Terraform in CI
Trivy and Checkov identify insecure configurations—such as wildcard IAM permissions and `0.0.0.0/0` Security Group rules—before deployment. This prevents insecure infrastructure from reaching production, reduces remediation costs, and avoids exposing resources to attackers.
