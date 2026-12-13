# Conventions

Names and formats shared by more than one part of the project. Change them here first, then in the code.

Items marked **(proposed)** are a starting point: agree on them before the work that depends on them.

## Sites

| Site | Label value | Router | Role |
| --- | --- | --- | --- |
| Edge A | `edgeA` | R1 | Runs chains for the first group of homes |
| Edge B | `edgeB` | R5 | Runs chains for the second group of homes |
| Fog | `fog` | R8 | Backup copies, regional |
| Cloud | `cloud` | R4 | Backup copies, central |

Kubernetes nodes carry the label `site=<label value>`.

## Routers

- Names `r1` to `r8` in files and in containerlab; "R1" to "R8" in text.
- Minimum version: `r1` (edge A), `r5` (edge B), `r2` (core), `r4` (cloud).
- Full version adds `r3`, `r6`, `r7` (core) and `r8` (fog).

## IP plan (proposed)

The router number is reused in the site subnet, so addresses are easy to read.

| What | Range | Example |
| --- | --- | --- |
| Router loopbacks | `10.0.0.<n>/32` | R5 = `10.0.0.5` |
| Router-to-router links | `10.255.<a><b>.0/31` (a < b) | R1-R2 = `10.255.12.0/31` |
| Site subnet behind router n | `10.10.<n>.0/24` | edge B = `10.10.5.0/24` |

**Open question for KAN-9:** how pod traffic of each site is routed through its router. With one cluster, pod addresses come from one cluster-wide range, so we need per-site routes (or a per-site pod range) that send inter-site traffic to the local router.

## Service chains (proposed)

- Chain name: `thermo-<site>-<n>`, e.g. `thermo-edgeA-1`. At least 2 chains per edge site.
- Backup copies keep the chain name and run in fog or cloud with the label `role=backup`; primaries have `role=primary`.
- Steps of a chain: `ingest`, `infer`, `respond`.

## Intent

- One `ServiceLevel` object per chain, in [`intent/`](../intent/).
- Field `latencyTargetMs`: end-to-end target, in milliseconds.

## Metrics (proposed)

| Metric | Type | Labels | Source |
| --- | --- | --- | --- |
| `chain_latency_seconds` | histogram | `chain`, `site`, `role` | services (KAN-13) |
| `chain_latency_target_seconds` | gauge | `chain` | exported from the intent (KAN-15) |
| Router interface and queue counters | counters | `source` (router), `interface_name` | gNMIc (KAN-12) |

Telemetry period: **one value for the whole project** (proposed 1 s), set in [`telemetry/`](../telemetry/). Report it with every result.

## Logs (proposed)

**Controller decision log** (KAN-16): one JSON object per line.

```json
{"ts": "2027-01-15T10:32:01.120Z", "chain": "thermo-edgeA-1", "trigger": "ChainLatencyHigh",
 "analysis": "node-down", "action": "move", "params": {"to": "edgeA-node2"}, "result": "ok", "mode": "both"}
```

**Fault log** (KAN-22): one CSV row per fault.

```
run_id,fault,scale,target,start_ts,end_ts
3,pod-kill,pod,thermo-edgeA-1,2027-01-15T10:32:00.000Z,2027-01-15T10:33:00.000Z
```

Timestamps are UTC, ISO 8601, millisecond precision, so the two logs can be lined up.

## Git

- Branch per Jira ticket: `KAN-<n>-<short-name>`.
- Commit messages start with the Jira key: `KAN-7: add 4-router topology`.
