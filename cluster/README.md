# cluster: Kubernetes sites

Owner: David. Jira: KAN-8 (cluster), KAN-9 (connect sites to routers, with Luka).

One Kubernetes cluster on the lab host. Each site is a set of nodes labelled `site=edgeA|edgeB|fog|cloud` (see [conventions](../docs/conventions.md)).

## Create the cluster (KAN-8)

Inside the Linux VM (OrbStack machine `clab`), from the repo root:

```bash
cluster/create-cluster.sh
```

It installs kind and kubectl if missing, creates the cluster `sites` from `kind-sites.yaml` (1 control plane, 1 worker per site), labels the workers, and checks that a pod pinned to each site lands there. Delete with `kind delete cluster --name sites`.

**Why kind:** it runs Kubernetes nodes as Docker containers in the same Docker as the containerlab routers, which makes KAN-9 (wiring sites to routers) possible on one machine.

## Files

| File | Purpose |
| --- | --- |
| `kind-sites.yaml` | Cluster definition: 4 workers labelled `site=edgeA|edgeB|fog|cloud` |
| `create-cluster.sh` | Installs tools if missing, creates and checks the cluster |
| `install-addons.sh` | metrics-server, Chaos Mesh, Argo CD, and the intent (latency targets) |

## To add

| File | Purpose |
| --- | --- |
| `addons/` | metrics-server, Chaos Mesh, Argo CD installs |
| `wiring/` | KAN-9: attach each site's nodes to its router and add the routes |

## Done when

- **KAN-8:** `kubectl get nodes -L site` shows the four sites; a pod pinned to a site lands only there.
- **KAN-9:** a `traceroute` between pods in two sites goes through the routers, and shutting a backbone link changes latency or reachability.

KAN-9 is the riskiest step of the project: until pod traffic crosses the routers, network faults have no effect on the services.

## References

- [Chaos Mesh documentation](https://chaos-mesh.org/docs/)
- [containerlab documentation](https://containerlab.dev/)
