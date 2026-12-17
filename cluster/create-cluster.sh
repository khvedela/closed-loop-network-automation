#!/usr/bin/env bash
# Creates the four-site Kubernetes cluster from cluster/kind-sites.yaml (KAN-8).
# Safe to re-run: an existing cluster is kept, and the site labels are re-applied.
# shellcheck source=../scripts/lib.sh
source "$(dirname "$0")/../scripts/lib.sh"

require_linux
require_docker
have kind || die "kind is not installed. Run: make tools"

if grep -qx "$CLUSTER_NAME" < <(kind get clusters 2>/dev/null); then
  ok "Cluster '$CLUSTER_NAME' already exists; keeping it"
else
  log "Creating cluster '$CLUSTER_NAME' (first run downloads the node image, a few minutes)"
  kind create cluster --name "$CLUSTER_NAME" --config cluster/kind-sites.yaml
fi

require_cluster

# The labels are also in kind-sites.yaml; applying them here keeps the result
# the same whatever kind version created the cluster.
log "Labelling workers by site"
for i in "${!SITES[@]}"; do
  kubectl label node "$(worker_name $((i + 1)))" "site=${SITES[$i]}" --overwrite >/dev/null
done

kubectl get nodes -L site
ok "Cluster ready. Next: make addons, then make verify"
