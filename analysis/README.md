# Lab M6.04 — Diagnose Degraded System and Write Root Cause Analysis

## Scenario

Simulated production incident: Database connection pool exhaustion during an unplanned
3x traffic spike caused by a marketing campaign launched without engineering notification.

**Symptom:** API P95 latency spiked from 300ms to 5,000ms with a 5% error rate.
**Duration:** 60 minutes (14:00–15:00 UTC, Jan 20, 2024).
**Root Cause:** DB connection pool capped at 20 connections; exhausted under surge.

---

## Investigation Summary

Applied the RED and USE frameworks in sequence to systematically narrow from symptom to root cause.

### RED Method (service health)

| Signal   | Normal   | Incident  | Change |
|----------|----------|-----------|--------|
| Rate     | 500/min  | 1,500/min | +3x    |
| Errors   | 0.1%     | 5.0%      | +50x   |
| Duration | 300ms P95| 5,000ms   | +16x   |

All three signals elevated simultaneously → systemic bottleneck, not an outlier.

### USE Method (resource bottleneck)

| Resource             | Utilization | Saturation | Errors | Status   |
|----------------------|-------------|------------|--------|----------|
| CPU                  | 45%         | Normal     | None   | OK       |
| Memory               | 70%         | No swap    | None   | OK       |
| Disk I/O             | 20%         | Normal     | None   | OK       |
| Network              | 30%         | Normal     | None   | OK       |
| DB Connection Pool   | **100%**    | **Queuing**| **Yes**| **CRITICAL** |

CPU and memory eliminated as causes. DB connection pool failed all three USE checks.

---

## Key Findings

- Root cause: **Database connection pool exhausted (max: 20 connections)**
- Traffic increased 3x due to uncoordinated marketing campaign launch
- CPU and memory remained normal — ruling out all infrastructure-level causes
- Root cause identified in **< 30 minutes** using RED → USE methodology
- Fix applied in **< 5 minutes** (config change, no deployment)

---

## Timeline of Discovery

| Time (T+) | Action |
|-----------|--------|
| T+0 min   | CloudWatch alarm fired — high latency detected |
| T+5 min   | On-call engineer paged and responded |
| T+10 min  | RED method applied — confirmed elevated rate, errors, duration |
| T+20 min  | USE method applied — CPU, memory, disk, network all normal |
| T+25 min  | DB connection pool identified at 100% utilization |
| T+30 min  | Root cause confirmed |
| T+35 min  | Immediate fix applied — pool increased from 20 → 50 |
| T+40 min  | Service recovering — queue draining |
| T+50 min  | Latency returned to baseline |
| T+60 min  | Incident closed |

---

## Verification (Post-Fix)

| Metric              | During Incident | After Fix | Target   |
|---------------------|-----------------|-----------|----------|
| P95 Latency         | 5,000ms         | 400ms     | < 500ms  |
| Error Rate          | 5.0%            | 0.2%      | < 0.5%   |
| Pool Utilization    | 100%            | 60%       | < 80%    |

---

## Repository Contents

```
analysis/
├── README.md                          ← This file
├── cloudwatch-investigation.sh        ← Runnable AWS CLI investigation script
├── red-method-analysis.md             ← RED method findings (Rate, Errors, Duration)
├── use-method-analysis.md             ← USE method findings (all resources)
├── proposals/
│   ├── immediate-fix.md               ← Pool size increase (low risk, fast)
│   └── long-term-fix.md               ← Dynamic pool + RDS Proxy + alarms
└── rca/
    ├── root-cause-analysis.md         ← Full RCA document
    └── lessons-learned.md             ← Technical, process, and cultural lessons
```

---

## Action Items (Summary)

| Priority | Action | Owner | Due |
|----------|--------|-------|-----|
| P1 | Add CloudWatch alarm: pool > 80% | Sarah | Jan 25 |
| P1 | Document connection pool sizing | Mike | Jan 22 |
| P1 | Add pool exhaustion runbook | Alex | Jan 30 |
| P1 | Require eng sign-off for campaigns | Manager | Jan 26 |
| P2 | Implement dynamic pool auto-scaling | Mike | Feb 5 |
| P2 | Load test at 5x traffic | Team | Feb 10 |
| P3 | Migrate reads to RDS read replica | Architecture | Mar 31 |
| P3 | Implement circuit breaker on DB layer | Backend | Mar 31 |

---

## How to Run the Investigation Script

```bash
# 1. Edit variables at the top of the script
vim cloudwatch-investigation.sh

# 2. Ensure AWS CLI is configured
aws configure list

# 3. Run and save output
./cloudwatch-investigation.sh 2>&1 | tee investigation-output.txt
```

---

## Prevention Summary

| Layer | Measure |
|-------|---------|
| Monitoring | Alarm on `DBConnectionPoolUsage > 80%` |
| Auto-scaling | Dynamic pool size based on request rate |
| Communication | Engineering sign-off required for campaigns |
| Load Testing | Test at 3–5x normal traffic before launches |
| Infrastructure | RDS Proxy for managed connection pooling |
| Planning | Quarterly capacity review meetings |
