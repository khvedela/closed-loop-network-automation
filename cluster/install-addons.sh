#!/usr/bin/env bash
# Installs the cluster add-ons (end of KAN-8, start of KAN-11):
#   - metrics-server  (CPU and memory per pod; the controller reads it later)
#   - Chaos Mesh      (fault injection, KAN-20)
#   - Argo CD         (applies the intent from Git, KAN-11)
#   - the ServiceLevel resource and the example latency targets (KAN-11)
# Run inside the Linux VM, from the repo root, after cluster/create-cluster.sh:
#   cluster/install-addons.sh
set -euo pipefail

kubectl config use-context kind-sites >/dev/null

case "$(uname -m)" in
  aarch64|arm64) ARCH=arm64 ;;
  *)             ARCH=amd64 ;;
esac

if ! command -v helm >/dev/null 2>&1; then
  echo "Installing helm"
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

echo "== metrics-server"
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
# kind's kubelets use self-signed certificates.
kubectl -n kube-system patch deployment metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' \
  2>/dev/null || true

echo "== Chaos Mesh"
helm repo add chaos-mesh https://charts.chaos-mesh.org >/dev/null
helm repo update >/dev/null
# kind nodes run containerd, not Docker.
helm upgrade --install chaos-mesh chaos-mesh/chaos-mesh \
  --namespace chaos-mesh --create-namespace \
  --set chaosDaemon.runtime=containerd \
  --set chaosDaemon.socketPath=/run/containerd/containerd.sock

echo "== Argo CD"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

echo "== Intent: ServiceLevel resource and example targets"
kubectl apply -f intent/servicelevel-crd.yaml
kubectl wait --for=condition=Established crd/servicelevels.topic4.io --timeout=60s
kubectl apply -f intent/servicelevels.yaml

echo
echo "Waiting for add-ons to start (up to 5 minutes)..."
kubectl -n kube-system rollout status deployment/metrics-server --timeout=300s || true
kubectl -n chaos-mesh  rollout status deployment/chaos-controller-manager --timeout=300s || true
kubectl -n argocd      rollout status deployment/argocd-server --timeout=300s || true

echo
echo "== Status"
kubectl get pods -n chaos-mesh
kubectl get pods -n argocd
echo
echo "Latency targets now in the cluster:"
kubectl get servicelevels
echo
echo "Argo CD admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' 2>/dev/null | base64 -d; echo
