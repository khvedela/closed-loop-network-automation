#!/usr/bin/env bash
# Shared helpers. Every script sources this file first:
#   source "$(dirname "$0")/../scripts/lib.sh"
# It sets strict mode, moves to the repository root and loads versions.env.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# shellcheck source=../versions.env
source "$REPO_ROOT/versions.env"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  ok\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror\033[0m %s\n' "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

# CPU architecture in the form release downloads use.
arch() {
  case "$(uname -m)" in
    aarch64 | arm64) echo arm64 ;;
    x86_64 | amd64) echo amd64 ;;
    *) die "Unsupported CPU: $(uname -m)" ;;
  esac
}

require_linux() {
  [[ "$(uname -s)" == Linux ]] ||
    die "Run this inside the Linux VM, not on macOS. See docs/setup.md."
}

require_docker() {
  have docker || die "Docker is not installed. See docs/setup.md, step 2."
  docker info >/dev/null 2>&1 ||
    die "Docker is not running, or user $(id -un) cannot use it yet. Start Docker, or log out of the VM and back in, then retry."
}

require_cluster() {
  have kind || die "kind is not installed. Run: make tools"
  grep -qx "$CLUSTER_NAME" < <(kind get clusters 2>/dev/null) ||
    die "Cluster '$CLUSTER_NAME' does not exist. Run: make cluster"
  kubectl config use-context "kind-$CLUSTER_NAME" >/dev/null
}

# Sites in a fixed order; worker i (1-based) belongs to site i.
# shellcheck disable=SC2034 # used by the scripts that source this file
SITES=(edgeA edgeB fog cloud)

# kind names workers <cluster>-worker, <cluster>-worker2, ... in config order.
worker_name() {
  local i="$1"
  if [[ "$i" -eq 1 ]]; then echo "$CLUSTER_NAME-worker"; else echo "$CLUSTER_NAME-worker$i"; fi
}
