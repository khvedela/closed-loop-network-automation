#!/usr/bin/env bash
# Installs the cluster add-ons at the versions pinned in versions.env:
#   metrics-server  CPU and memory per pod, read by the controller
#   Chaos Mesh      fault injection (KAN-20)
#   Argo CD         applies the intent from Git (KAN-11)
# and applies the intent: the ServiceLevel resource and the latency targets.
# Safe to re-run: every step is an apply or an upgrade.
# shellcheck source=../scripts/lib.sh
source "$(dirname "$0")/../scripts/lib.sh"

require_linux
require_cluster
have helm || die "helm is not installed. Run: make tools"

log "metrics-server $METRICS_SERVER_VERSION"
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_SERVER_VERSION/components.yaml"
# kind's kubelets use self-signed certificates, so metrics-server must not verify them.
args="$(kubectl -n kube-system get deployment metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}')"
if [[ "$args" != *kubelet-insecure-tls* ]]; then
  kubectl -n kube-system patch deployment metrics-server --type=json \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
fi

log "Chaos Mesh $CHAOS_MESH_VERSION"
helm repo add chaos-mesh https://charts.chaos-mesh.org >/dev/null 2>&1 || true
helm repo update chaos-mesh >/dev/null
# kind nodes run containerd, not Docker.
helm upgrade --install chaos-mesh chaos-mesh/chaos-mesh \
  --version "$CHAOS_MESH_VERSION" \
  --namespace chaos-mesh --create-namespace \
  --set chaosDaemon.runtime=containerd \
  --set chaosDaemon.socketPath=/run/containerd/containerd.sock

log "Argo CD $ARGOCD_VERSION"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
# --server-side: some Argo CD CRDs are too large for a client-side apply.
kubectl apply --server-side --force-conflicts -n argocd \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/$ARGOCD_VERSION/manifests/install.yaml"

log "Intent: ServiceLevel resource and latency targets"
kubectl apply -f intent/servicelevel-crd.yaml
kubectl wait --for=condition=Established crd/servicelevels.topic4.io --timeout=60s >/dev/null
kubectl apply -f intent/servicelevels.yaml

log "Waiting for the add-ons to start (up to 5 minutes each)"
kubectl -n kube-system rollout status deployment/metrics-server --timeout=300s
kubectl -n chaos-mesh rollout status deployment/chaos-controller-manager --timeout=300s
kubectl -n argocd rollout status deployment/argocd-server --timeout=300s

ok "Add-ons ready. Next: make verify"
