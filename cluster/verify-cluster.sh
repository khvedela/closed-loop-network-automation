#!/usr/bin/env bash
# Checks the KAN-8 acceptance criteria and exits non-zero if one fails:
#   1. every worker carries the right site label
#   2. a pod pinned to a site is scheduled on that site's worker
#   3. the latency targets (ServiceLevels) are in the cluster
# Changes nothing except a short-lived test pod per site, deleted afterwards.
# shellcheck source=../scripts/lib.sh
source "$(dirname "$0")/../scripts/lib.sh"

require_linux
require_cluster

failures=0
pass() { ok "$1"; }
fail() { printf '\033[1;31mFAIL\033[0m %s\n' "$1"; failures=$((failures + 1)); }

log "1. Site labels"
kubectl get nodes -L site
for i in "${!SITES[@]}"; do
  node="$(worker_name $((i + 1)))"
  label="$(kubectl get node "$node" -o jsonpath='{.metadata.labels.site}' 2>/dev/null || true)"
  if [[ "$label" == "${SITES[$i]}" ]]; then pass "$node is site ${SITES[$i]}"; else fail "$node has site '${label}', expected ${SITES[$i]}"; fi
done

log "2. Placement: one test pod pinned to each site"
cleanup() { kubectl delete pod -l app=placement-check --ignore-not-found --wait=false >/dev/null 2>&1 || true; }
trap cleanup EXIT
for site in "${SITES[@]}"; do
  name="placement-check-$(tr '[:upper:]' '[:lower:]' <<<"$site")"
  kubectl run "$name" --image=busybox:1.36 --restart=Never --labels=app=placement-check \
    --overrides="{\"spec\":{\"nodeSelector\":{\"site\":\"$site\"}}}" \
    --command -- sleep 60 >/dev/null
done
kubectl wait --for=condition=Ready pod -l app=placement-check --timeout=120s >/dev/null ||
  warn "Not all test pods became ready; checking where they were scheduled anyway"
for i in "${!SITES[@]}"; do
  site="${SITES[$i]}"
  name="placement-check-$(tr '[:upper:]' '[:lower:]' <<<"$site")"
  node="$(kubectl get pod "$name" -o jsonpath='{.spec.nodeName}')"
  expected="$(worker_name $((i + 1)))"
  if [[ "$node" == "$expected" ]]; then pass "pod for $site runs on $node"; else fail "pod for $site runs on '${node:-unscheduled}', expected $expected"; fi
done

log "3. Latency targets"
if kubectl get servicelevels >/dev/null 2>&1 && [[ -n "$(kubectl get servicelevels -o name)" ]]; then
  kubectl get servicelevels
  pass "$(kubectl get servicelevels -o name | wc -l | tr -d ' ') latency targets in the cluster"
else
  fail "no ServiceLevels found (run: make addons)"
fi

echo
if [[ "$failures" -eq 0 ]]; then ok "All checks passed"; else die "$failures check(s) failed"; fi
