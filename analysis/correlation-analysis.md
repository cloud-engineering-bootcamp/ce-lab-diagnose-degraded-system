# Correlation Analysis

## Observed Sequence

1. The application was healthy before the test.
2. Controlled CPU load was introduced on the EC2 instance.
3. Concurrent HTTP traffic was sent through the Application Load Balancer.
4. Request volume increased.
5. EC2 CPU utilization increased significantly.
6. P95 application response time increased during the same incident window.
7. Memory remained comparatively stable.
8. CPU load and concurrent traffic were removed.
9. Application health and performance recovered.

## Correlation

The strongest temporal correlation was between:

- increased CPU utilization;
- increased request workload; and
- increased P95 TargetResponseTime.

Memory did not show the same saturation pattern.

Application logs did not indicate an application crash as the primary cause.

## Root Cause

**CPU saturation on a single EC2 application instance under controlled concurrent workload.**

## Evidence

- `rca/evidence/incident-request-count.json`
- `rca/evidence/incident-p95.json`
- `rca/evidence/incident-cpu.json`
- `rca/evidence/incident-memory.json`
- `rca/evidence/incident-application-logs.json`
- `rca/evidence/use-live-snapshot.txt`
- CloudWatch dashboard screenshots
