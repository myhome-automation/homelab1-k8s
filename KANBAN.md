# Kanban Board — homelab1-k8s

> Auto-generated from story definitions. Mirrors the GitHub Project board.

## Done ✅

| Story | Epic | Description |
|-------|------|-------------|
| S-01 | EPIC-1 | Install k3s v1.35.5 with flannel disabled, cluster-cidr=10.244.0.0/16 |
| S-02 | EPIC-1 | Deploy Calico CNI v3.27.0 via Tigera operator (VXLAN, 10.244.0.0/16) |
| S-03 | EPIC-1 | Deploy NGINX Ingress Controller 4.15.1 with LoadBalancer IP 192.168.1.191 |
| S-04 | EPIC-1 | Configure path-based ingress routes for all services (/argocd, /grafana, etc.) |
| S-05 | EPIC-1 | Configure hostname-based ingress for Vault and Consul via nip.io |
| S-06 | EPIC-2 | Deploy HashiCorp Vault 0.32.0 (Raft storage, HA enabled) |
| S-07 | EPIC-2 | Initialize Vault with 3-of-2 Shamir unseal threshold; save keys gitignored |
| S-08 | EPIC-2 | Enable Vault KV v2 at secret/ |
| S-09 | EPIC-2 | Enable Vault Kubernetes auth; configure eso-role and consul-server-role |
| S-10 | EPIC-2 | Build Vault PKI chain: Root CA (pki/, RSA 4096, 10yr) → Intermediate CA (pki_int/, 5yr) |
| S-11 | EPIC-2 | Enable Vault Consul secrets engine; wire to Consul bootstrap token |
| S-12 | EPIC-2 | Deploy External Secrets Operator 2.5.0; create ClusterSecretStore vault-backend |
| S-13 | EPIC-2 | Deploy HashiCorp Consul 2.0.0; bootstrap ACL; bind anonymous-read policy |
| S-14 | EPIC-2 | Configure Consul Connect CA backed by Vault PKI (72h leaf certs) |
| S-15 | EPIC-3 | Deploy kube-prometheus-stack 81.6.2 (Prometheus, Grafana, Alertmanager) |
| S-16 | EPIC-3 | Configure Grafana sub-path serving at /grafana; set admin password |
| S-17 | EPIC-3 | Configure Prometheus external URL and route prefix at /prometheus |
| S-18 | EPIC-3 | Configure Alertmanager external URL and route prefix at /alertmanager |
| S-19 | EPIC-4 | Deploy ArgoCD (stable manifest, server-side apply for large CRDs) |
| S-20 | EPIC-4 | Patch ArgoCD server: --insecure --rootpath=/argocd; set admin password |
| S-21 | EPIC-4 | Write idempotent install.sh (21 steps, set -euo pipefail, tee logging) |
| S-22 | EPIC-4 | Create CI pipeline: validate → unit-tests + smoke-tests + security-scan |
| S-23 | EPIC-4 | Write unit-tests.sh: 19 assertions covering pods, vault, consul, ESO, ingress |
| S-24 | EPIC-4 | Write smoke-tests.sh: 10 HTTP checks + ArgoCD/Grafana/Prometheus auth |
| S-25 | EPIC-4 | Add security scan stage: Gitleaks + Trivy + Checkov + Kubesec |
| S-26 | EPIC-4 | Configure CD pipeline: deploy on tag push via self-hosted runner |
| S-27 | EPIC-4 | Configure release pipeline: semantic versioning from conventional commits |

## In Progress 🔄

| Story | Epic | Description |
|-------|------|-------------|
| S-28 | EPIC-4 | Register self-hosted GitHub Actions runner with live token |

## To Do 📋

| Story | Epic | Description |
|-------|------|-------------|
| S-29 | EPIC-2 | Automate Vault unseal on pod restart (k8s CronJob or init container) |
| S-30 | EPIC-3 | Add Grafana dashboards for Vault and Consul metrics |
| S-31 | EPIC-3 | Configure Alertmanager rules for sealed Vault and unhealthy Consul |
| S-32 | EPIC-1 | Add Calico NetworkPolicy to restrict cross-namespace traffic |
| S-33 | EPIC-4 | Add ArgoCD application manifests to GitOps repo for all workloads |
| S-34 | EPIC-2 | Rotate Vault root token; distribute operator tokens via ESO |
