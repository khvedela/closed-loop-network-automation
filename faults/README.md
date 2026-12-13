# faults: breaking the lab on purpose

Owner: Luka. Jira: KAN-20 (Chaos Mesh), KAN-21 (link and site failure), KAN-22 (campaign runner).

| Scale | Example | Tool |
| --- | --- | --- |
| Pod | Kill the `infer` pod of one chain | Chaos Mesh `PodChaos` |
| Node | Stop one node of a site | Chaos Mesh, or drain/stop |
| Link | Shut one backbone link | Script, gNMI or containerlab |
| Site | Remove a whole site | Script: stop its nodes and cut its router link |
| Delay, loss | +50 ms, +200 ms; 5 %, 20 % | Chaos Mesh `NetworkChaos` or `tc netem` |

## To add

| File | Purpose |
| --- | --- |
| `chaos-mesh/` | One manifest per fault, targets chosen by labels |
| `scripts/` | Link and site failure, each with a restore command |
| `campaigns/` | Campaign files: list of faults, durations, repetitions, seed |
| `run_campaign.py` | Runs a campaign and writes the fault log (format in [conventions](../docs/conventions.md)) |

Every fault must have a restore that brings the lab back to its start state.

## References

- [Chaos Mesh](https://github.com/chaos-mesh/chaos-mesh) and its [documentation](https://chaos-mesh.org/docs/)
- Basiri et al., [Chaos Engineering](https://ieeexplore.ieee.org/document/7436642), IEEE Software 2016
