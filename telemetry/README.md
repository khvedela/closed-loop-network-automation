# telemetry: what the loop sees

Owners: Luka (KAN-12 router telemetry, KAN-14 dashboard), David (KAN-15 alert rules). Latency metric from the services: KAN-13.

Router counters streamed over gNMI by gNMIc, application latency from the services, both stored in Prometheus and shown on one Grafana dashboard.

## To add

| File | Purpose |
| --- | --- |
| `gnmic.yaml` | Subscriptions to interface and queue counters on every router |
| `prometheus.yaml` | Scrape config |
| `alerts/` | Alert rules on the latency targets and on network symptoms (KAN-15) |
| `grafana/` | Dashboard JSON and provisioning (KAN-14) |

**Telemetry period:** set once (proposed 1 s) and reported with every result. Time to detect can never be shorter than it.

## References

- Starter lab: [srl-labs/srl-telemetry-lab](https://github.com/srl-labs/srl-telemetry-lab)
- [gNMIc](https://gnmic.openconfig.net/) and [openconfig/gnmic](https://github.com/openconfig/gnmic) (examples/deployments)
- [Prometheus alerting rules](https://prometheus.io/docs/prometheus/latest/configuration/alerting_rules/)
- [Grafana provisioning](https://grafana.com/docs/grafana/latest/administration/provisioning/)
