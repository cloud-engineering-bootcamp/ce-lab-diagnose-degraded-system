# Immediate Fix Proposal

## Problem

The single EC2 application instance became CPU saturated during a high-concurrency workload, causing increased application response latency.

## Immediate Mitigation

1. Remove or terminate the abnormal CPU-consuming workload.
2. Reduce unnecessary request pressure where possible.
3. Confirm the Flask systemd service remains active.
4. Confirm `/health` returns HTTP 200.
5. Confirm the ALB target returns to `healthy`.
6. Verify CPU utilization and P95 latency return toward baseline.

## Temporary Capacity Option

If legitimate workload remains above the capacity of the current instance, temporarily scale vertically to an instance type with greater CPU capacity.

## Verification

The mitigation is successful when:

- application health returns HTTP 200;
- target group status is healthy;
- CPU falls toward the normal baseline;
- P95 latency falls toward the normal baseline;
- 5XX errors remain within acceptable limits.

## Risk

Stopping an abnormal CPU-consuming process is low risk.

Vertical instance resizing can involve service interruption and increased AWS cost.

## Rollback

If an instance resize introduces problems, restore the previous instance type after collecting evidence and validating application compatibility.
