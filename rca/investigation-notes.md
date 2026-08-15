# Investigation Notes

## Incident

Controlled high-CPU/high-concurrency degradation test.

## Environment

- Region: us-east-1
- EC2 Instance: i-0bafba2b22f610d78
- Application: Python Flask
- Application Port: 5000
- Load Balancer: Application Load Balancer
- CloudWatch Agent: Enabled
- Application Log Group: /aws/application/api

## Incident Window

- Start: 2026-08-15T11:54:39Z
- End: 2026-08-15T12:34:20Z

## Investigation Approach

The investigation used two structured troubleshooting methods.

### RED

1. Rate — checked Application Load Balancer RequestCount.
2. Errors — checked target HTTP 5XX responses.
3. Duration — checked P95 TargetResponseTime.

### USE

1. Utilization — checked CPU and memory.
2. Saturation — examined CPU utilization and live system load.
3. Errors — reviewed application logs and service health.

## Investigation Result

RED established that application latency increased during the test.

USE showed CPU was the dominant saturated infrastructure resource while memory remained comparatively stable.

Correlation between CPU utilization and P95 latency identified CPU saturation as the primary root cause.

## Evidence

Raw CloudWatch results are stored in `rca/evidence/`.

Dashboard screenshots are stored in `screenshots/`.

## Recorded Timeline
```text
2026-08-15T10:57:20Z | Controlled incident started
2026-08-15T11:54:47Z | Controlled incident started
2026-08-15T11:59:50Z | 50-concurrent-request load started
2026-08-15T12:00:36Z | 50-concurrent-request load started
2026-08-15T12:20:21Z | 50-concurrent-request load started
2026-08-15T12:20:44Z | 50-concurrent-request load started
2026-08-15T12:36:07Z | CPU/load injection stopped; recovery started
```
