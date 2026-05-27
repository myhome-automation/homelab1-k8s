# homelab1-k8s — Project Stories & Kanban

This repo tracks the stories, progress, and outcomes for the **homelab1-k8s** project:
a production-grade single-node k3s cluster on Rocky Linux 9 at `192.168.1.191`.

## What Was Built

A full GitOps + secrets-management platform from scratch:

| Component | Version | Purpose |
|-----------|---------|---------|
| k3s | v1.35.5 | Kubernetes distribution |
| Calico CNI | v3.27.0 | Network policy + pod networking |
| NGINX Ingress | 4.15.1 | Unified HTTP entry point |
| kube-prometheus-stack | 81.6.2 | Metrics, dashboards, alerting |
| ArgoCD | stable | GitOps continuous delivery |
| HashiCorp Vault | 0.32.0 | Secrets engine + PKI root/intermediate CA |
| HashiCorp Consul | 2.0.0 | Service mesh (mTLS via Vault PKI) |
| External Secrets Op | 2.5.0 | Vault → K8s secret sync |
| GitHub Actions CI | — | Validate → Test → Security scan → Deploy |

## Project Board

See the [GitHub Project board](../../projects) for live Kanban status.

Stories are grouped into 4 epics:

- **Epic 1 — Core Platform** (`EPIC-1`)
- **Epic 2 — Secrets & Identity** (`EPIC-2`)
- **Epic 3 — Observability** (`EPIC-3`)
- **Epic 4 — CI/CD & GitOps** (`EPIC-4`)
