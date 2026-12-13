# lab: the backbone

Owner: Luka. Jira: KAN-7 (4 routers), KAN-23 (grow to 8).

Nokia SR Linux routers in containerlab, managed over gNMI.

## Files

| File | Purpose |
| --- | --- |
| `topology-4r.clab.yml` | Minimum version: r1 (edge A), r2 (core), r4 (cloud), r5 (edge B) |
| `set-link-delays.sh` | Applies the 1-3 ms one-way backbone delays |
| `configs/` (to add) | Startup configs per router: interfaces, IGP, gNMI |
| `topology-8r.clab.yml` (to add, KAN-23) | Full version with r1 to r8 |

## Start, stop, reset

```bash
sudo containerlab deploy  -t lab/topology-4r.clab.yml
sudo lab/set-link-delays.sh
sudo containerlab destroy -t lab/topology-4r.clab.yml --cleanup
```

## Done when (KAN-7)

- One command brings the lab up from a clean host.
- Ping works between all routers' loopbacks, with the configured delays.
- `gnmic` can read interface counters from every router.

## References

- Starter lab: [srl-labs/srl-telemetry-lab](https://github.com/srl-labs/srl-telemetry-lab)
- [containerlab documentation](https://containerlab.dev/)
- [Learn SR Linux](https://learn.srlinux.dev/)

Each SR Linux router needs over 1 GB of RAM: check the host before growing to 8.
