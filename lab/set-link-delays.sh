#!/usr/bin/env bash
# Apply the backbone link delays from the topic: 1-3 ms one-way, 1 Gbit/s (KAN-7).
# Uses containerlab's built-in netem tool. Check the flags against
# `containerlab tools netem set --help` for your containerlab version.
#
# Usage: sudo lab/set-link-delays.sh
set -euo pipefail

LAB=cl4

# node  interface  delay
LINKS=(
  "r1 e1-1 2ms"   # r1-r2
  "r2 e1-2 2ms"   # r2-r5
  "r5 e1-2 3ms"   # r5-r4
  "r4 e1-2 3ms"   # r4-r1
  "r2 e1-3 1ms"   # r2-r4
)

for entry in "${LINKS[@]}"; do
  read -r node iface delay <<<"$entry"
  echo "clab-${LAB}-${node} ${iface}: delay ${delay}, rate 1 Gbit/s"
  containerlab tools netem set -n "clab-${LAB}-${node}" -i "${iface}" \
    --delay "${delay}" --rate 1000000
done

# Delay is applied on one side of each link, so it is the one-way delay.
# The site-to-router delay (0.5 ms) is set where the sites are attached (KAN-9).
