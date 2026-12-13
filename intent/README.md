# intent: latency targets in Git

Owner: David. Jira: KAN-11.

The intent is what we want, not how: "chain thermo-edgeA-1 answers in under 20 ms". The controller compares live latency with these targets and acts on the gap.

| File | Purpose |
| --- | --- |
| `servicelevel-crd.yaml` | Defines the `ServiceLevel` resource |
| `servicelevels.yaml` | One target per chain (example values) |
| `argocd-app.yaml` (to add) | Argo CD Application that syncs this folder to the cluster |

## Change a target

Edit `latencyTargetMs` in `servicelevels.yaml`, commit, push. Argo CD applies it; check with:

```bash
kubectl get servicelevels
```

## Done when (KAN-11)

- A pushed change appears in the cluster with no manual step.
- Chain names match the services, the metrics labels and the alert rules.

## References

- [Argo CD documentation](https://argo-cd.readthedocs.io/en/stable/)
- [RFC 9315: Intent-Based Networking](https://www.rfc-editor.org/rfc/rfc9315)
