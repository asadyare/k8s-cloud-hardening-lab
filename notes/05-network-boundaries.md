# Lab 5: Network boundaries (K8s NetworkPolicies and AWS VPCs)

## Attack and Re-attack
- **Before:** From `hunger-check-deployment` in `big-monolith`, `curl` reached `kubernetes-goat-home-service` in `default` (`HTTP/1.1 200 OK`, saved in `evidence/05-network-before.txt`).
- **After:** Applied `default-deny-ingress` and `allow-trusted-frontend-to-home` (`k8s/hardened/05-network-policy.yaml`). Re-running the exact same `curl` timed out with exit code `28` (blocked by Calico).

## Kubernetes network security
By default, pods can communicate freely with other pods, which increases lateral movement risk if a pod is compromised. `default-deny-ingress` blocks incoming traffic by default, while explicit allow `NetworkPolicy` rules permit only trusted sources and required ports.

## AWS VPC equivalent
- **Public subnets:** Host internet-facing resources such as load balancers.
- **Private subnets:** Host application workloads without direct public internet access.
- **Security Groups:** Allow only explicitly required inbound and outbound traffic.
- **VPC Endpoints:** Allow private access to AWS services without routing traffic through the public internet.
- **Key principle:** Deny unnecessary communication and explicitly allow only required traffic, reducing lateral movement and attack surface.
