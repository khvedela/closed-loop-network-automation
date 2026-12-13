# experiments: E1 to E4

Owners: both. Jira: KAN-24 (baseline), KAN-25 to KAN-28 (E1 to E4), KAN-29 (tables and plots).

**Research question:** how fast can a closed loop detect and repair faults at different scales, and how much does it increase the time during which the AI service chains meet their latency target?

**Baseline:** no loop. Default Kubernetes and routing-protocol behaviour only.

| Experiment | What changes | What is measured | Output |
| --- | --- | --- | --- |
| E1 Fault scale | Pod, node, link, site | Time to detect, time to repair | Table: fault x times |
| E2 Service level | Loop on or off | Share of time within the latency target | Bar chart |
| E3 Actions | Compute only vs compute + network | Time to repair; config changes per incident | Table |
| E4 Stability | Thresholds and timers | Oscillations (the loop cancels its own changes) | Time line |

## Rules

- Each run is defined by a campaign file in [`../faults/campaigns/`](../faults/) and the controller settings, both saved next to the results.
- Raw data goes in `results/<experiment>/raw/`, figures and tables in `results/<experiment>/`.
- One script regenerates every figure and table from raw data (KAN-29).
- Report the telemetry period, the alert delay and the number of repetitions with every result.
