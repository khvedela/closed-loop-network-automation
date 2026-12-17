# cluster: Kubernetes sites

Owner: David. Jira: KAN-8 (cluster), KAN-9 (connect sites to routers, with Luka).

One Kubernetes cluster (kind) inside the Linux VM. Each site is one worker labelled `site=edgeA|edgeB|fog|cloud` (see [conventions](../docs/conventions.md)). Full setup from scratch: [docs/setup.md](../docs/setup.md).

## Commands

Run from the repository root, inside the VM:

| Command | What it does |
| --- | --- |
| `make cluster` | Creates the cluster from `kind-sites.yaml` and labels the workers |
| `make addons` | Installs metrics-server, Chaos Mesh, Argo CD; applies the latency targets |
| `make verify` | Checks labels, that a pod pinned to each site lands there, and the targets |

All three are safe to re-run. Delete the cluster with `make down` (also removes the backbone) or `kind delete cluster --name sites`.

**Why kind:** it runs the Kubernetes nodes as containers in the same Docker as the containerlab routers, which is what makes wiring sites to routers (KAN-9) possible on one machine.

## Files

| File | Purpose |
| --- | --- |
| `kind-sites.yaml` | Cluster definition: 1 control plane, 1 worker per site |
| `create-cluster.sh` | Creates the cluster; re-applies the site labels |
| `install-addons.sh` | Add-ons at the versions pinned in [`versions.env`](../versions.env), plus the intent |
| `verify-cluster.sh` | KAN-8 acceptance checks; exits non-zero on any failure |
| `wiring/` (to add, KAN-9) | Attach each site's worker to its router and add the routes |

## Done when

- **KAN-8:** `make verify` passes.
- **KAN-9:** a `traceroute` between pods in two sites goes through the routers, and shutting a backbone link changes latency or reachability.

KAN-9 is the riskiest step of the project: until pod traffic crosses the routers, network faults have no effect on the services.

## References

- [kind](https://kind.sigs.k8s.io/)
- [Chaos Mesh documentation](https://chaos-mesh.org/docs/)
- [Argo CD documentation](https://argo-cd.readthedocs.io/en/stable/)
