#!/usr/bin/env bash
# Installs kind, kubectl and helm at the versions pinned in versions.env.
# Skips a tool that is already at the right version; replaces it otherwise.
# Docker and containerlab are installed separately (docs/setup.md, step 2).
# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

require_linux
ARCH="$(arch)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

install_bin() { sudo install -m 0755 "$1" "/usr/local/bin/$2"; }

# kind
current="$(kind version 2>/dev/null | awk '{print $2}' || true)"
if [[ "$current" == "$KIND_VERSION" ]]; then
  ok "kind $KIND_VERSION"
else
  log "Installing kind $KIND_VERSION (was: ${current:-none})"
  curl -fsSLo "$TMP/kind" "https://kind.sigs.k8s.io/dl/$KIND_VERSION/kind-linux-$ARCH"
  install_bin "$TMP/kind" kind
fi

# kubectl
current="$(kubectl version --client -o json 2>/dev/null | sed -n 's/.*"gitVersion": *"\([^"]*\)".*/\1/p' | head -1 || true)"
if [[ "$current" == "$KUBECTL_VERSION" ]]; then
  ok "kubectl $KUBECTL_VERSION"
else
  log "Installing kubectl $KUBECTL_VERSION (was: ${current:-none})"
  curl -fsSLo "$TMP/kubectl" "https://dl.k8s.io/release/$KUBECTL_VERSION/bin/linux/$ARCH/kubectl"
  install_bin "$TMP/kubectl" kubectl
fi

# helm
current="$(helm version --short 2>/dev/null | cut -d+ -f1 || true)"
if [[ "$current" == "$HELM_VERSION" ]]; then
  ok "helm $HELM_VERSION"
else
  log "Installing helm $HELM_VERSION (was: ${current:-none})"
  curl -fsSL "https://get.helm.sh/helm-$HELM_VERSION-linux-$ARCH.tar.gz" | tar -xz -C "$TMP"
  install_bin "$TMP/linux-$ARCH/helm" helm
fi

ok "Tools ready"
