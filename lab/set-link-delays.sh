#!/usr/bin/env bash
# Applies the backbone link delays from the topic: 1-3 ms one-way, 1 Gbit/s (KAN-7).
# Uses containerlab's built-in netem tool; delay is set on one side of each link,
# so it is the one-way delay. Safe to re-run: netem settings are replaced.
# The site-to-router delay (0.5 ms) is set where the sites are attached (KAN-9).
# shellcheck source=../scripts/lib.sh
source "$(dirname "$0")/../scripts/lib.sh"

require_linux

# node  interface  delay      (link)
LINKS=(
  "r1 e1-1 2ms" # r1-r2
  "r2 e1-2 2ms" # r2-r5
  "r5 e1-2 3ms" # r5-r4
  "r4 e1-2 3ms" # r4-r1
  "r2 e1-3 1ms" # r2-r4
)

log "Setting link delays on lab '$LAB_NAME'"
for entry in "${LINKS[@]}"; do
  read -r node iface delay <<<"$entry"
  sudo containerlab tools netem set -n "clab-$LAB_NAME-$node" -i "$iface" \
    --delay "$delay" --rate 1000000 >/dev/null
  ok "$node $iface: $delay one-way, 1 Gbit/s"
done
