#!/usr/bin/env bash
# Deploys the router backbone from $LAB_TOPOLOGY and sets the link delays (KAN-7).
# Safe to re-run: a running lab is kept and only the delays are re-applied.
# To rebuild from scratch: make lab-down, then make lab.
# shellcheck source=../scripts/lib.sh
source "$(dirname "$0")/../scripts/lib.sh"

require_linux
require_docker
have containerlab || die "containerlab is not installed. See docs/setup.md, step 2."

if grep -q "^clab-$LAB_NAME-" < <(docker ps --format '{{.Names}}'); then
  ok "Lab '$LAB_NAME' already running; keeping it"
else
  log "Deploying lab '$LAB_NAME' from $LAB_TOPOLOGY with $SRLINUX_IMAGE"
  sudo env SRLINUX_IMAGE="$SRLINUX_IMAGE" containerlab deploy -t "$LAB_TOPOLOGY"
fi

lab/set-link-delays.sh
sudo containerlab inspect -t "$LAB_TOPOLOGY"
ok "Lab ready"
