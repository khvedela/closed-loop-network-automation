# Single entry point for the environment. Run `make` to list the targets.
# Everything runs inside the Linux VM (see docs/setup.md). Versions and names
# come from versions.env.

include versions.env

SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help
.PHONY: help doctor tools cluster addons verify argocd lab lab-down up status down lint

help: ## List the targets
	@echo "Usage: make <target>"
	@echo
	@grep -hE '^[a-z-]+:.*## ' Makefile | \
	  awk 'BEGIN {FS = ":.*## "} {printf "  \033[1m%-10s\033[0m %s\n", $$1, $$2}'

doctor: ## Check the host: tools, pinned versions, cluster and lab state
	@scripts/doctor.sh

tools: ## Install kind, kubectl and helm at the pinned versions
	@scripts/install-tools.sh

cluster: tools ## Create the four-site Kubernetes cluster (KAN-8)
	@cluster/create-cluster.sh

addons: ## Install metrics-server, Chaos Mesh, Argo CD and the latency targets
	@cluster/install-addons.sh

verify: ## Check site labels, pod placement and latency targets
	@cluster/verify-cluster.sh

argocd: ## Open the Argo CD web UI at https://<vm>.orb.local:8080 (Ctrl-C to stop)
	@echo "user: admin   password: $$(kubectl --context kind-$(CLUSTER_NAME) -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"
	@echo "open https://$$(hostname).orb.local:8080 (Mac with OrbStack) or https://localhost:8080; accept the self-signed certificate"
	@kubectl --context kind-$(CLUSTER_NAME) -n argocd port-forward --address 0.0.0.0 svc/argocd-server 8080:443

lab: ## Deploy the router backbone and set link delays (KAN-7)
	@lab/deploy.sh

lab-down: ## Destroy the router backbone
	@sudo containerlab destroy -t $(LAB_TOPOLOGY) --cleanup

up: cluster addons lab verify ## Build everything from scratch, then verify

status: ## Show nodes, add-on pods, latency targets and routers
	@kubectl --context kind-$(CLUSTER_NAME) get nodes -L site 2>/dev/null || echo "cluster $(CLUSTER_NAME): not created"
	@echo
	@kubectl --context kind-$(CLUSTER_NAME) get servicelevels 2>/dev/null || true
	@echo
	@sudo containerlab inspect -t $(LAB_TOPOLOGY) 2>/dev/null || echo "lab $(LAB_NAME): not running"

down: ## Delete the cluster and destroy the backbone
	@kind delete cluster --name $(CLUSTER_NAME) || true
	@sudo containerlab destroy -t $(LAB_TOPOLOGY) --cleanup || true

lint: ## Check shell scripts and YAML (same checks as CI)
	@shellcheck -x -P SCRIPTDIR scripts/*.sh cluster/*.sh lab/*.sh
	@yamllint -s .
