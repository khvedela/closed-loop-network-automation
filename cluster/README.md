# cluster: Kubernetes sites

Owner: David. Jira: KAN-8 (cluster), KAN-9 (connect sites to routers, with Luka).

One Kubernetes cluster on the lab host. Each site is a set of nodes labelled `site=edgeA|edgeB|fog|cloud` (see [conventions](../docs/conventions.md)).

## To add

| File | Purpose |
| --- | --- |
| `create-cluster.sh` | Creates the cluster (kind, k3d or kubeadm: say which and why) and labels the nodes |
| `addons/` | metrics-server, Chaos Mesh, Argo CD installs |
| `wiring/` | KAN-9: attach each site's nodes to its router and add the routes |

## Done when

- **KAN-8:** `kubectl get nodes -L site` shows the four sites; a pod pinned to a site lands only there.
- **KAN-9:** a `traceroute` between pods in two sites goes through the routers, and shutting a backbone link changes latency or reachability.

KAN-9 is the riskiest step of the project: until pod traffic crosses the routers, network faults have no effect on the services.

## References

- [Chaos Mesh documentation](https://chaos-mesh.org/docs/)
- [containerlab documentation](https://containerlab.dev/)
