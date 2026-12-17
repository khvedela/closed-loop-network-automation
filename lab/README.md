# lab: the backbone

Owner: Luka. Jira: KAN-7 (4 routers), KAN-23 (grow to 8).

Nokia SR Linux routers in containerlab, managed over gNMI.

## Files

| File | Purpose |
| --- | --- |
| `topology-4r.clab.yml` | Minimum version: r1 (edge A), r2 (core), r4 (cloud), r5 (edge B) |
| `deploy.sh` | Deploys the topology (keeps a running lab) and sets the delays |
| `set-link-delays.sh` | Applies the 1-3 ms one-way backbone delays |
| `configs/` (to add) | Startup configs per router: interfaces, IGP, gNMI |
| `topology-8r.clab.yml` (to add, KAN-23) | Full version with r1 to r8 |

The router image version is pinned in [`versions.env`](../versions.env) (`SRLINUX_IMAGE`).

## Start, stop, reset

Inside the VM, from the repository root (full setup: [docs/setup.md](../docs/setup.md)):

```bash
make lab        # deploy and set delays; safe to re-run
make status     # see what is running
make lab-down   # destroy; make lab rebuilds it identically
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
