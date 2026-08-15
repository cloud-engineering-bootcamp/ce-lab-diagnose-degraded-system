# USE Method Analysis

## Incident Window

- Start: 2026-08-15T11:54:39Z
- End: 2026-08-15T12:34:20Z
- Instance: i-0bafba2b22f610d78

## CPU

### Utilization

- Baseline maximum CPU: 2.0020354026593705%
- Incident maximum CPU: 100.0%

CPU utilization increased substantially during the controlled incident.

### Saturation

The CPU was deliberately loaded using one CPU-burning process per available vCPU.

Live system evidence is stored in:

`rca/evidence/use-live-snapshot.txt`

High CPU utilization combined with increased application latency indicates CPU processing capacity became the dominant bottleneck.

### Errors

No EC2 hardware/status error was identified as the primary cause.

### Status

**SATURATED**

## Memory

- Baseline maximum memory: 21.66340008521517%
- Incident maximum memory: 26.68385172560716%

Memory remained comparatively stable and did not exhibit the same saturation pattern as CPU.

### Status

**NORMAL / NOT PRIMARY BOTTLENECK**

## Application

The Flask service remained managed by systemd and the ALB target was monitored throughout the experiment.

Application log evidence is stored in:

`rca/evidence/incident-application-logs.json`

## Conclusion

The USE investigation identified CPU as the resource showing the strongest saturation.

Memory did not show an equivalent increase.

**Root cause: CPU saturation on the single EC2 application instance during concurrent workload.**
