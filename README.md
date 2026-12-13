# Closed-loop network automation for AI service levels

Topic 4 mini-project, by David Khvedelidze and Luka Tsivilashvili.

A controller keeps AI service chains (the thermostat services of the homes) within their latency target. It detects problems from router and application telemetry, and repairs them by moving or scaling services, or by changing the router configuration. The system is tested by injecting faults, from one pod up to a whole site.

- **Task board:** [Jira, project KAN](https://davidsworkspace-36263405.atlassian.net/jira/software/projects/KAN/boards/1). Every folder below names its tickets.
- **Conventions:** [docs/conventions.md](docs/conventions.md). Site names, router names, chain names, IP plan, metric and log formats. Read it before writing anything that another part reads.

## Architecture

```
  Management plane   Git intent ──► Loop controller ◄── Telemetry (Prometheus, Grafana)
                                        │  move / scale        ▲ counters, latency
  Sites (Kubernetes)    edge A     edge B     fog     cloud    │
                          │          │         │        │      │
  Backbone (containerlab) R1 ─────── R5 ────── R8 ──── R4 ─────┘  8 SR Linux routers, gNMI
```

- **Backbone:** 8 SR Linux routers in containerlab, managed over gNMI. Edge A on R1, edge B on R5, cloud on R4, fog on R8. Backbone links 1-3 ms one-way, 1 Gbit/s; site to router 0.5 ms.
- **Sites:** one Kubernetes cluster, nodes labelled `site=edgeA|edgeB|fog|cloud`. Chains run at the edge, with backups in fog and cloud.
- **Intent:** the latency target of each chain, as YAML in [`intent/`](intent/), applied by Argo CD.
- **Loop:** monitor, analyse, plan, execute. Compute actions (move, scale) and network actions (IGP metric, QoS).

**Minimum version first:** 4 routers (edge A, edge B, one core router, cloud). Grow to 8 only once the 4-router lab works end to end.

## Repository layout

| Folder | What goes there | Jira | Owner |
| --- | --- | --- | --- |
| [`lab/`](lab/) | containerlab topology, router configs, link delays | KAN-7, KAN-23 | Luka |
| [`cluster/`](cluster/) | Kubernetes cluster setup, site labels, add-ons, site-to-router wiring | KAN-8, KAN-9 | David |
| [`services/`](services/) | Thermostat service chains, images, manifests | KAN-10 | Luka |
| [`intent/`](intent/) | Latency targets (the intent) and the Argo CD application | KAN-11 | David |
| [`telemetry/`](telemetry/) | gNMIc, Prometheus, alert rules, Grafana dashboard | KAN-12 to KAN-15 | Luka, alerts David |
| [`controller/`](controller/) | The loop controller (kopf operator) | KAN-16 to KAN-19, KAN-31, KAN-32 | David |
| [`faults/`](faults/) | Chaos Mesh manifests, link and site failure scripts, campaign runner | KAN-20 to KAN-22 | Luka |
| [`experiments/`](experiments/) | Campaign files and analysis scripts for E1 to E4 | KAN-24 to KAN-29 | Both |
| [`results/`](results/) | Raw data and figures, one folder per experiment | KAN-24 to KAN-29 | Both |
| [`docs/`](docs/) | Conventions, design notes, report material | KAN-30 | Both |

## Getting started

1. Read [docs/conventions.md](docs/conventions.md) together and settle the open questions in it.
2. Luka: bring up the 4-router lab in [`lab/`](lab/) (KAN-7).
3. David: create the cluster in [`cluster/`](cluster/) (KAN-8).
4. Together: connect the sites to the routers (KAN-9). This is the riskiest step; do it early.

## Working rules

- Small commits, merged often. A branch per Jira ticket, named after it, e.g. `KAN-7-backbone`.
- Put the Jira key in commit messages (`KAN-7: add 4-router topology`) so Jira links them.
- Nothing is configured by hand without being written down here: the lab must be rebuildable from this repo.
