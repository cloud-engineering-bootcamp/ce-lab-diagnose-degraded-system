#Solution: Lab M6.04 — Diagnose Degraded System and Write Root Cause Note

## Overview

This repository documents a controlled high-latency incident investigation using AWS CloudWatch, RED, USE and root cause analysis techniques.

## Scenario

A Python Flask application running on an Amazon Linux 2023 EC2 instance behind an Application Load Balancer was deliberately placed under CPU and concurrent HTTP load.

## Root Cause

CPU saturation on the single EC2 application instance.

## Key Findings

- Request volume increased during the test.
- CPU utilization increased substantially.
- P95 response latency increased during CPU saturation.
- Memory remained comparatively stable.
- Removing the artificial load restored normal behavior.

## Investigation Method

### RED

Rate → RequestCount  
Errors → HTTPCode_Target_5XX_Count  
Duration → TargetResponseTime P95

### USE

Utilization → CPU + memory  
Saturation → CPU + live load/process evidence  
Errors → application logs + service health

## Evidence

See:

- `analysis/red-method-analysis.md`
- `analysis/use-method-analysis.md`
- `analysis/correlation-analysis.md`
- `rca/root-cause-analysis.md`
- `rca/evidence/`
- `screenshots/`

## Reflection

### 1. Why use RED first, then USE?

RED begins from the service/user perspective and determines how the service is failing.

USE then investigates the underlying resources to determine why the failure is occurring.

In simple terms:

RED = What is happening?

USE = Why is it happening?

### 2. How did correlation help identify root cause?

The CPU increase and P95 latency increase occurred during the same controlled incident window.

Memory did not show the same saturation pattern.

The temporal correlation therefore strongly supported CPU saturation as the root cause.

### 3. Immediate vs long-term fixes

An immediate fix restores service quickly and safely.

A long-term fix changes the system or operational process so the same failure is less likely to recur.

### 4. Why write an RCA after resolution?

Recovery restores the service, but an RCA explains why the incident happened, captures evidence, records lessons learned and creates preventative actions.

### 5. How is severity determined?

Severity should reflect user impact, scope, duration, availability, business impact and whether a workaround exists.

Because this incident was intentionally generated in a lab environment, no real production users were affected.

## Conclusion

The lab demonstrated how RED identifies service degradation and USE isolates the underlying resource bottleneck. CloudWatch metrics and logs provided objective evidence that CPU saturation was responsible for increased application latency.

