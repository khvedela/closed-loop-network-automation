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

## Quick start

The environment runs in one Linux VM (on a Mac: OrbStack). Full guide, requirements and troubleshooting: **[docs/setup.md](docs/setup.md)**.

```bash
git clone https://github.com/khvedela/closed-loop-network-automation
cd closed-loop-network-automation
make doctor     # what is installed, what is missing
make up         # cluster + add-ons + router backbone, then checks
make            # list all commands
```

Every version is pinned in [`versions.env`](versions.env), and every step is safe to re-run, so any machine that follows the guide builds the same environment. `make down` removes everything; `make up` brings it back.

| Folder | Status |
| --- | --- |
| `cluster/` | Cluster, add-ons and checks scripted (KAN-8) |
| `lab/` | 4-router topology and delays scripted; router configs to add (KAN-7) |
| everything else | Planned; see each folder's README |

## Working rules

- Small commits, merged often. A branch per Jira ticket, named after it, e.g. `KAN-7-backbone`.
- Put the Jira key in commit messages (`KAN-7: add 4-router topology`) so Jira links them.
- Nothing is configured by hand without being scripted here: the environment must be rebuildable from this repo with `make up`.
- Run `make lint` before pushing; CI runs the same checks on every push.
