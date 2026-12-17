#!/usr/bin/env bash
# Checks the host and prints what is installed against what versions.env pins.
# Changes nothing. Exits non-zero if something required is missing.
# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

problems=0
check() { # check <label> <found> <wanted|-> [required]
  local label="$1" found="$2" wanted="$3" required="${4:-yes}"
  if [[ -z "$found" ]]; then
    if [[ "$required" == yes ]]; then
      printf '  \033[1;31mmissing\033[0m  %-14s\n' "$label"; problems=$((problems + 1))
    else
      printf '  \033[1;33mmissing\033[0m  %-14s (optional)\n' "$label"
    fi
  elif [[ "$wanted" != - && "$found" != "$wanted" ]]; then
    printf '  \033[1;33mdiffers\033[0m  %-14s %s (pinned %s, run: make tools)\n' "$label" "$found" "$wanted"
  else
    printf '  \033[1;32mok\033[0m       %-14s %s\n' "$label" "$found"
  fi
}

log "Host"
printf '  %-23s %s %s\n' "system" "$(uname -s)" "$(uname -m)"
if [[ -r /proc/meminfo ]]; then
  printf '  %-23s %s GB\n' "memory" "$(awk '/MemTotal/ {printf "%.0f", $2/1024/1024}' /proc/meminfo)"
fi
printf '  %-23s %s\n' "CPU cores" "$(nproc 2>/dev/null || sysctl -n hw.ncpu)"
[[ "$(uname -s)" == Linux ]] || warn "Not Linux: run the environment inside the VM (docs/setup.md)."

log "Tools"
check docker       "$(docker version --format '{{.Server.Version}}' 2>/dev/null || true)" -
check containerlab "$(containerlab version 2>/dev/null | awk '/version:/ {print $2; exit}' || true)" -
check kind         "$(kind version 2>/dev/null | awk '{print $2}' || true)" "$KIND_VERSION"
check kubectl      "$(kubectl version --client -o json 2>/dev/null | sed -n 's/.*"gitVersion": *"\([^"]*\)".*/\1/p' | head -1 || true)" "$KUBECTL_VERSION"
check helm         "$(helm version --short 2>/dev/null | cut -d+ -f1 || true)" "$HELM_VERSION"

log "Environment"
if have kind && grep -qx "$CLUSTER_NAME" < <(kind get clusters 2>/dev/null); then
  ok "cluster '$CLUSTER_NAME' exists"
else
  printf '  -        cluster %s not created (make cluster)\n' "$CLUSTER_NAME"
fi
if have docker && grep -q "^clab-$LAB_NAME-" < <(docker ps --format '{{.Names}}' 2>/dev/null); then
  ok "lab '$LAB_NAME' running ($(docker ps --format '{{.Names}}' | grep -c "^clab-$LAB_NAME-") nodes)"
else
  printf '  -        lab %s not running (make lab)\n' "$LAB_NAME"
fi

if [[ "$problems" -gt 0 ]]; then
  die "$problems required tool(s) missing. See docs/setup.md."
fi
