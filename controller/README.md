# controller: the loop

Owner: David. Jira: KAN-16 (scaffold), KAN-17 (compute actions), KAN-18 (network actions), KAN-19 (stability), KAN-31 (ML predictor), KAN-32 (root cause).

A Kubernetes operator written with kopf (Python) running a monitor, analyse, plan, execute loop.

| Stage | Does | Reads / writes |
| --- | --- | --- |
| `monitor` | Collects alerts and metrics | Prometheus, `ServiceLevel` objects |
| `analyse` | Which chain violates its target, and why | Telemetry, later the ML predictor and root-cause rules |
| `plan` | Chooses the action | Mode setting, cooldown and hysteresis state |
| `execute` | Applies it and checks the result | Kubernetes API (move, scale), gNMI `Set` (IGP metric, QoS) |

## Settings the experiments need

- `mode`: `compute`, `network` or `both` (E3), plus `dry-run`.
- Thresholds, cooldown and hysteresis timers (E4), changeable without a rebuild.
- Decision log: one JSON line per decision, format in [conventions](../docs/conventions.md).

## References

- [kopf](https://github.com/nolar/kopf) and its [documentation](https://kopf.readthedocs.io/en/stable/)
- [gNMI specification](https://github.com/openconfig/reference/blob/master/rpc/gnmi/gnmi-specification.md)
- Kephart and Chess, [The Vision of Autonomic Computing](https://doi.org/10.1109/MC.2003.1160055) (origin of the MAPE loop)
