# Root Cause Analysis: High Latency During CPU Saturation

## Executive Summary

**Incident:** Elevated API response latency during a controlled high-load test  
**Incident Start:** 2026-08-15T11:54:39Z  
**Incident End:** 2026-08-15T12:34:20Z  
**Root Cause:** CPU saturation on the single EC2 application instance  
**Status:** Resolved

The incident was intentionally created in the lab environment to practice evidence-based troubleshooting.

Concurrent application requests were generated while CPU-intensive processes consumed available EC2 processing capacity.

CloudWatch RED analysis identified increased service latency, and USE analysis identified CPU as the primary saturated resource.

## Impact

This was a controlled lab incident; therefore no real production users or revenue were affected.

Observed technical impact included:

- elevated CPU utilization;
- increased application request load;
- increased P95 response latency;
- 0 target 5XX responses;
- measured error rate of 0.0%.

## Baseline

- Maximum CPU: 2.0020354026593705%
- Highest observed P95 latency: 2.04 ms
- Average request rate: 3.9 requests/minute
- Maximum memory utilization: 21.66340008521517%

## Incident Metrics

- Maximum CPU: 100.0%
- Highest observed P95 latency: 82.92 ms
- Average request rate: 2586.75 requests/minute
- Maximum memory utilization: 26.68385172560716%
- Target 5XX responses: 0
- Error rate: 0.0%

## Root Cause

### Problem

The single EC2 application instance became CPU saturated.

### Causal Chain

1. Controlled CPU-intensive processes were started.
2. Concurrent HTTP workload was generated through the ALB.
3. Available CPU processing capacity became highly utilized.
4. Flask request processing competed for CPU time.
5. Application response latency increased.
6. Memory remained comparatively stable.
7. Application health recovered after the artificial workload was removed.

### Root Cause Statement

**High application latency was caused by CPU saturation on the single EC2 application instance during concurrent workload.**

## Evidence

- AWS/EC2 CPUUtilization
- AWS/ApplicationELB RequestCount
- AWS/ApplicationELB TargetResponseTime
- AWS/ApplicationELB HTTPCode_Target_5XX_Count
- CWAgent mem_used_percent
- CloudWatch application logs
- Live EC2 process/load snapshot
- CloudWatch dashboard screenshots

## Resolution

The artificial CPU workload and concurrent request generator were terminated.

The Flask service remained under systemd management.

Application health was verified directly and through the Application Load Balancer.

## Immediate Fix

Remove the abnormal CPU-consuming workload and verify service health and resource recovery.

## Long-Term Fix

Introduce horizontal scaling and additional capacity behind the existing Application Load Balancer, supported by capacity testing and CloudWatch alarms.

## Lessons Learned

### What Went Well

- RED provided a structured service-level starting point.
- USE narrowed the investigation to infrastructure resources.
- CloudWatch supplied objective evidence.
- ALB metrics allowed request/latency correlation.
- CWAgent provided memory visibility.
- systemd kept the application persistent during investigation.

### What Could Be Improved

- A single EC2 instance provides limited resilience.
- Additional CPU saturation alerting would improve detection.
- Capacity testing should be repeatable.
- Additional resource and process metrics could improve diagnosis.
- Horizontal auto-scaling would reduce single-instance capacity risk.

## Action Items

### Immediate

- [x] Stop artificial CPU workload
- [x] Verify Flask application health
- [x] Verify ALB target health
- [ ] Add/verify CPU warning alarm
- [ ] Add/verify latency warning alarm

### Short-Term

- [ ] Define service latency SLO
- [ ] Create repeatable load-test procedure
- [ ] Create high-CPU incident runbook
- [ ] Review CloudWatch dashboard thresholds

### Long-Term

- [ ] Evaluate Auto Scaling Group deployment
- [ ] Establish capacity-planning process
- [ ] Review instance sizing using observed workload
- [ ] Automate performance regression testing

## Final Status

**Resolved**
