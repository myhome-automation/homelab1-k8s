#!/usr/bin/env bash
# Creates the homelab1-k8s GitHub repo + Project board with all stories.
# Usage: GITHUB_TOKEN=ghp_xxx bash setup-github-project.sh
set -euo pipefail

TOKEN="${GITHUB_TOKEN:?Set GITHUB_TOKEN=ghp_xxx}"
ORG="myhome-automation"
REPO="homelab1-k8s"
API="https://api.github.com"
AUTH=(-H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28")

echo "==> Creating repo $ORG/$REPO"
curl -sf -X POST "$API/orgs/$ORG/repos" "${AUTH[@]}" \
  -d "{\"name\":\"$REPO\",\"description\":\"Home k3s cluster infrastructure stories and kanban\",\"private\":false}" \
  | python3 -c "import sys,json; d=json.load(sys.stdin); print('Repo:', d.get('html_url','error: '+str(d)))"

echo "==> Pushing content"
git remote add origin "git@github.com:$ORG/$REPO.git" 2>/dev/null || true
git push -u origin main

echo "==> Creating GitHub Project (board)"
PROJECT_ID=$(curl -sf -X POST "$API/orgs/$ORG/projects" "${AUTH[@]}" \
  -H "Accept: application/vnd.github.inertia-preview+json" \
  -d "{\"name\":\"homelab1-k8s Kanban\",\"body\":\"Stories and progress for the home k3s cluster build-out\"}" \
  | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['id'])")
echo "Project ID: $PROJECT_ID"

echo "==> Creating columns"
for col in "To Do" "In Progress" "Done"; do
  COL_ID=$(curl -sf -X POST "$API/projects/$PROJECT_ID/columns" "${AUTH[@]}" \
    -H "Accept: application/vnd.github.inertia-preview+json" \
    -d "{\"name\":\"$col\"}" \
    | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])")
  echo "  Column '$col' ID=$COL_ID"
  # store for card creation
  case "$col" in
    "To Do")       TODO_COL=$COL_ID ;;
    "In Progress") WIP_COL=$COL_ID ;;
    "Done")        DONE_COL=$COL_ID ;;
  esac
done

create_issue() {
  local title="$1" body="$2" labels="$3"
  curl -sf -X POST "$API/repos/$ORG/$REPO/issues" "${AUTH[@]}" \
    -d "{\"title\":\"$title\",\"body\":\"$body\",\"labels\":[$labels]}" \
    | python3 -c "import sys,json; print(json.load(sys.stdin)['number'])"
}

add_card() {
  local col_id="$1" issue_id="$2"
  curl -sf -X POST "$API/projects/columns/$col_id/cards" "${AUTH[@]}" \
    -H "Accept: application/vnd.github.inertia-preview+json" \
    -d "{\"content_id\":$issue_id,\"content_type\":\"Issue\"}" >/dev/null
}

echo "==> Creating labels"
for label_color in \
  "EPIC-1:Core Platform:0075ca" \
  "EPIC-2:Secrets & Identity:e4e669" \
  "EPIC-3:Observability:d93f0b" \
  "EPIC-4:CI/CD & GitOps:0e8a16"; do
  name="${label_color%%:*}"
  rest="${label_color#*:}"
  desc="${rest%%:*}"
  color="${rest##*:}"
  curl -sf -X POST "$API/repos/$ORG/$REPO/labels" "${AUTH[@]}" \
    -d "{\"name\":\"$name\",\"color\":\"$color\",\"description\":\"$desc\"}" >/dev/null 2>&1 || true
done

echo "==> Creating Done issues and cards"
declare -A DONE_STORIES=(
  ["S-01 Install k3s v1.35.5"]="Install k3s v1.35.5 with flannel disabled, cluster-cidr=10.244.0.0/16|\"EPIC-1\""
  ["S-02 Deploy Calico CNI"]="Deploy Calico CNI v3.27.0 via Tigera operator (VXLAN, 10.244.0.0/16)|\"EPIC-1\""
  ["S-03 Deploy NGINX Ingress"]="Deploy NGINX Ingress Controller 4.15.1 with LoadBalancer IP 192.168.1.191|\"EPIC-1\""
  ["S-04 Path-based ingress routes"]="Configure path-based ingress routes for all services (/argocd, /grafana, etc.)|\"EPIC-1\""
  ["S-05 Hostname-based ingress (nip.io)"]="Configure hostname-based ingress for Vault and Consul via nip.io|\"EPIC-1\""
  ["S-06 Deploy HashiCorp Vault"]="Deploy HashiCorp Vault 0.32.0 (Raft storage, HA enabled)|\"EPIC-2\""
  ["S-07 Initialize Vault"]="Initialize Vault with 3-of-2 Shamir unseal threshold; save keys gitignored|\"EPIC-2\""
  ["S-08 Enable Vault KV v2"]="Enable Vault KV v2 secret engine at secret/|\"EPIC-2\""
  ["S-09 Vault Kubernetes auth"]="Enable Vault Kubernetes auth; configure eso-role and consul-server-role|\"EPIC-2\""
  ["S-10 Vault PKI chain"]="Build Vault PKI chain: Root CA (pki/, RSA 4096, 10yr) → Intermediate CA (pki_int/, 5yr)|\"EPIC-2\""
  ["S-11 Vault Consul secrets engine"]="Enable Vault Consul secrets engine; wire to Consul bootstrap token|\"EPIC-2\""
  ["S-12 ESO ClusterSecretStore"]="Deploy External Secrets Operator 2.5.0; create ClusterSecretStore vault-backend|\"EPIC-2\""
  ["S-13 Deploy Consul + ACL bootstrap"]="Deploy HashiCorp Consul 2.0.0; bootstrap ACL; bind anonymous-read policy|\"EPIC-2\""
  ["S-14 Consul Connect CA via Vault PKI"]="Configure Consul Connect CA backed by Vault PKI (72h leaf certs)|\"EPIC-2\""
  ["S-15 Deploy kube-prometheus-stack"]="Deploy kube-prometheus-stack 81.6.2 (Prometheus, Grafana, Alertmanager)|\"EPIC-3\""
  ["S-16 Grafana sub-path config"]="Configure Grafana sub-path serving at /grafana; set admin password|\"EPIC-3\""
  ["S-17 Prometheus external URL"]="Configure Prometheus external URL and route prefix at /prometheus|\"EPIC-3\""
  ["S-18 Alertmanager external URL"]="Configure Alertmanager external URL and route prefix at /alertmanager|\"EPIC-3\""
  ["S-19 Deploy ArgoCD"]="Deploy ArgoCD (stable manifest, server-side apply for large CRDs)|\"EPIC-4\""
  ["S-20 ArgoCD --insecure --rootpath"]="Patch ArgoCD server: --insecure --rootpath=/argocd; set admin password|\"EPIC-4\""
  ["S-21 Idempotent install.sh"]="Write idempotent install.sh (21 steps, set -euo pipefail, tee logging)|\"EPIC-4\""
  ["S-22 CI pipeline 4-stage"]="Create CI pipeline: validate + unit-tests + smoke-tests + security-scan|\"EPIC-4\""
  ["S-23 Unit tests (19 assertions)"]="Write unit-tests.sh: 19 assertions covering pods, vault, consul, ESO, ingress|\"EPIC-4\""
  ["S-24 Smoke tests (10 HTTP checks)"]="Write smoke-tests.sh: 10 HTTP checks + ArgoCD/Grafana/Prometheus auth|\"EPIC-4\""
  ["S-25 Security scan stage"]="Add security scan stage: Gitleaks + Trivy + Checkov + Kubesec|\"EPIC-4\""
  ["S-26 CD pipeline on tag push"]="Configure CD pipeline: deploy on tag push via self-hosted runner|\"EPIC-4\""
  ["S-27 Semantic release pipeline"]="Configure release pipeline: semantic versioning from conventional commits|\"EPIC-4\""
)
for title in "${!DONE_STORIES[@]}"; do
  IFS='|' read -r body labels <<< "${DONE_STORIES[$title]}"
  issue_id=$(create_issue "$title" "$body" "$labels")
  curl -sf -X PATCH "$API/repos/$ORG/$REPO/issues/$issue_id" "${AUTH[@]}" \
    -d '{"state":"closed"}' >/dev/null
  add_card "$DONE_COL" "$issue_id"
  echo "  Done: $title (#$issue_id)"
done

echo "==> Creating In Progress issues"
issue_id=$(create_issue "S-28 Register self-hosted GitHub Actions runner" \
  "Register self-hosted runner with a live GitHub token and verify CI triggers on push" \
  '"EPIC-4"')
add_card "$WIP_COL" "$issue_id"
echo "  In Progress: S-28 (#$issue_id)"

echo "==> Creating To Do issues"
declare -A TODO_STORIES=(
  ["S-29 Automate Vault unseal on restart"]="Add k8s CronJob or init container to auto-unseal Vault after pod restart|\"EPIC-2\""
  ["S-30 Grafana dashboards for Vault/Consul"]="Add Grafana dashboards for Vault and Consul metrics|\"EPIC-3\""
  ["S-31 Alertmanager rules for Vault/Consul"]="Configure Alertmanager rules for sealed Vault and unhealthy Consul|\"EPIC-3\""
  ["S-32 Calico NetworkPolicy cross-namespace"]="Add Calico NetworkPolicy to restrict cross-namespace traffic|\"EPIC-1\""
  ["S-33 ArgoCD application manifests"]="Add ArgoCD Application manifests to GitOps repo for all workloads|\"EPIC-4\""
  ["S-34 Rotate Vault root token"]="Rotate Vault root token; distribute operator tokens via ESO|\"EPIC-2\""
)
for title in "${!TODO_STORIES[@]}"; do
  IFS='|' read -r body labels <<< "${TODO_STORIES[$title]}"
  issue_id=$(create_issue "$title" "$body" "$labels")
  add_card "$TODO_COL" "$issue_id"
  echo "  To Do: $title (#$issue_id)"
done

echo ""
echo "All done! Visit: https://github.com/orgs/$ORG/projects"
