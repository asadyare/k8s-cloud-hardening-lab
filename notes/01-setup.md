# Lab 1: Local cluster setup and Kubernetes Goat

Cluster: Minikube profile `k8s-goat` (Kubernetes v1.35.1, Docker driver, Calico CNI).

## Cluster components
- `kube-apiserver`: Exposes the Kubernetes API and processes cluster requests.
- `etcd`: Stores Kubernetes cluster state and configuration.
- `kubelet`: Manages containers and pods on a node.
- `calico-node`: Provides pod networking, routing, and network policy enforcement.

## Exposure control
`0.0.0.0` exposes the service on all network interfaces, potentially allowing other machines to access it. Using `kubectl port-forward` on `127.0.0.1` restricts access to localhost, reducing exposure.

## Why `--cni=calico`
Installs Calico as the Container Network Interface (CNI), enabling pod networking and Kubernetes `NetworkPolicy` enforcement for security testing.
