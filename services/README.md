# services: thermostat service chains

Owner: Luka. Jira: KAN-10, KAN-13 (latency metric).

Each chain has three steps: `ingest` (receives thermostat readings), `infer` (AI model predicts the heating action), `respond` (sends the decision back). The latency target applies to the whole chain. The model can be simple: we measure latency, not accuracy.

## To add

| File | Purpose |
| --- | --- |
| `app/` | Python code of the three steps |
| `Dockerfile` | Image for the steps |
| `manifests/` | Deployments and Services per chain: primaries in edge A and B, backups in fog and cloud |
| `loadgen/` | Simulated thermostats sending readings, and the latency prober |

Names and labels: see [conventions](../docs/conventions.md) (`thermo-<site>-<n>`, `role=primary|backup`).

## Done when (KAN-10, KAN-13)

- With no fault, every chain is under its target.
- A backup copy in fog or cloud can be started and serves requests.
- `chain_latency_seconds` is in Prometheus with labels `chain`, `site`, `role`.
