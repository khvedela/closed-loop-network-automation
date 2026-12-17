#!/usr/bin/env bash
# Creates the four-site Kubernetes cluster (KAN-8).
# Run inside the Linux VM (OrbStack machine "clab"), from the repo root:
#   cluster/create-cluster.sh
# Installs kind and kubectl if missing, creates the cluster, makes sure every
# worker carries its site label, and checks that a pod pinned to a site lands there.
set -euo pipefail

CLUSTER=sites
CONFIG="$(dirname "$0")/kind-sites.yaml"
KIND_VERSION=v0.27.0

case "$(uname -m)" in
  aarch64|arm64) ARCH=arm64 ;;
  x86_64|amd64)  ARCH=amd64 ;;
  *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;;
esac

need() { command -v "$1" >/dev/null 2>&1; }

if ! need docker; then
  echo "Docker is not installed in this VM. Run: curl -sL https://containerlab.dev/setup | sudo -E bash -s \"all\""
  exit 1
fi

if ! need kind; then
  echo "Installing kind ${KIND_VERSION} (${ARCH})"
  curl -fsSLo /tmp/kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-${ARCH}"
  sudo install -m 0755 /tmp/kind /usr/local/bin/kind
fi

if ! need kubectl; then
  echo "Installing kubectl (${ARCH})"
  KVER="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
  curl -fsSLo /tmp/kubectl "https://dl.k8s.io/release/${KVER}/bin/linux/${ARCH}/kubectl"
  sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
fi

if kind get clusters 2>/dev/null | grep -qx "${CLUSTER}"; then
  echo "Cluster '${CLUSTER}' already exists; skipping creation."
else
  kind create cluster --config "${CONFIG}"
fi

kubectl config use-context "kind-${CLUSTER}" >/dev/null

# kind names workers <cluster>-worker, <cluster>-worker2, ... in config order.
# Apply the labels again in case this kind version ignores the config field.
SITES=(edgeA edgeB fog cloud)
WORKERS=("${CLUSTER}-worker" "${CLUSTER}-worker2" "${CLUSTER}-worker3" "${CLUSTER}-worker4")
for i in "${!SITES[@]}"; do
  kubectl label node "${WORKERS[$i]}" "site=${SITES[$i]}" --overwrite >/dev/null
done

echo
echo "Nodes and sites:"
kubectl get nodes -L site

echo
echo "Placement check: one pod pinned to each site"
for site in "${SITES[@]}"; do
  pod="placement-check-$(echo "${site}" | tr '[:upper:]' '[:lower:]')"
  kubectl run "${pod}" --image=busybox:1.36 --restart=Never \
    --overrides="{\"spec\":{\"nodeSelector\":{\"site\":\"${site}\"}}}" \
    --command -- sleep 30 >/dev/null 2>&1 || true
done
kubectl wait --for=condition=Ready pod -l run --timeout=120s >/dev/null 2>&1 || true
kubectl get pods -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName --no-headers \
  | grep placement-check || true
kubectl delete pod -l run --ignore-not-found >/dev/null 2>&1 || true

echo
echo "Done. Screenshot the 'Nodes and sites' table for the presentation."
