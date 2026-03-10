# Root Cause Analysis: High Latency Incident

**Incident ID:** INC-2024-0120-001
**Severity:** P1 (Critical)
**Status:** Resolved
**Author:** On-Call Engineer
**Date:** Jan 20, 2024

---

## Executive Summary

**Incident:** API latency increased from 300ms (P95) to 5,000ms (P95)
**Impact:** ~5,000 users experienced slow page loads; 5% error rate
**Duration:** 60 minutes (14:00–15:00 UTC, Jan 20, 2024)
**Root Cause:** Database connection pool exhaustion caused by unplanned 3x traffic spike
**Status:** Resolved — pool size increased and auto-scaling implemented

---

## Timeline

| Time (UTC) | Event |
|------------|-------|
| 14:00 | CloudWatch alarm triggered: High latency detected |
| 14:05 | On-call engineer paged via PagerDuty |
| 14:10 | Investigation started using RED method |
| 14:15 | Confirmed elevated error rate (5%) and P95 latency (5,000ms) |
| 14:20 | USE method applied across EC2, memory, disk, network, DB |
| 14:25 | DB connection pool identified at 100% utilization |
| 14:30 | ROOT CAUSE confirmed: Pool exhausted (max 20 connections) |
| 14:35 | Immediate fix deployed: Pool size increased to 50 |
| 14:40 | Service began recovering — queue draining |
| 14:50 | Latency returned to normal (P95 ~320ms) |
| 15:00 | Incident closed; post-mortem scheduled |

---

## Root Cause

**Problem:** Database connection pool exhausted under traffic surge.

**Causal chain:**
1. Marketing campaign launched without notifying engineering
2. Traffic increased 3x (500 → 1,500 requests/min)
3. Connection pool was statically sized for normal load (max: 20 connections)
4. Pool exhausted; incoming requests queued for available connections
5. Queue depth grew, causing request timeouts and HTTP 503/504 errors
6. Users experienced high latency and failed requests

**Evidence:**
- `DBConnectionPoolUsage` CloudWatch metric: 100% for 55 minutes
- Application logs: repeated `connection timeout after 5000ms` errors
- Traffic spike timestamp aligns exactly with latency spike
- CPU (45%), Memory (70%), Network (30%) all remained normal — ruling out resource exhaustion
- No database-side issues found; DB server was healthy

---

## Impact

| Category        | Detail                              |
|-----------------|-------------------------------------|
| Users Affected  | ~5,000                              |
| Duration        | 60 minutes                          |
| Error Rate      | 5% (approx. 4,500 failed requests)  |
| Revenue Impact  | ~$2,500 (estimated)                 |
| SLA Breach      | Yes — P95 exceeded 1,000ms SLO      |

**Severity Justification:** P1 — Service degraded (not fully down), impacting a significant user population with measurable revenue loss.

---

## Resolution

### Immediate Fix (14:35 UTC — applied in production)

```python
# config/database.py

# Before (caused exhaustion under load)
DB_CONNECTION_POOL_SIZE = 20
DB_CONNECTION_POOL_TIMEOUT = 5000  # ms

# After (emergency increase during incident)
DB_CONNECTION_POOL_SIZE = 50
DB_CONNECTION_POOL_TIMEOUT = 3000  # ms — fail faster, reduce queue buildup
```

**Effect:** Pool size increased to 50 connections, allowing the queued requests to drain within ~5 minutes.

### Why the immediate fix worked

Raising the pool size gave the application more concurrent database connections, reducing queue depth. Lowering the timeout caused failing requests to fail fast rather than holding threads, freeing capacity sooner.

---

## Prevention

### Short-term (within 1 week)

| Action | Owner | Target Date |
|--------|-------|-------------|
| Set pool size to 100 with validated DB server capacity | Backend Team | Jan 27 |
| Add CloudWatch alarm on `DBConnectionPoolUsage > 80%` | Platform Team | Jan 24 |
| Add runbook for connection pool exhaustion to on-call docs | On-Call Lead | Jan 24 |
| Require engineering notification for all campaigns expecting >20% traffic increase | Eng + Marketing | Jan 26 |

### Medium-term (within 1 month)

| Action | Owner | Target Date |
|--------|-------|-------------|
| Implement connection pool auto-scaling based on request rate | Backend Team | Feb 20 |
| Add load testing to CI/CD pipeline (simulate 5x traffic) | QA/DevOps | Feb 15 |
| Configure RDS Proxy to manage connection pooling at the infrastructure layer | Platform Team | Feb 28 |

```python
# config/database.py — target production config after medium-term fixes

DB_CONNECTION_POOL_MIN = 20
DB_CONNECTION_POOL_MAX = 100          # hard cap matching DB server max_connections
DB_CONNECTION_POOL_TIMEOUT = 3000     # fail fast to avoid thread pile-up
DB_CONNECTION_POOL_IDLE_TIMEOUT = 600 # reclaim idle connections after 10 min
DB_CONNECTION_POOL_MAX_OVERFLOW = 20  # allow burst above max temporarily
```

### Long-term (within 1 quarter)

| Action | Owner | Target Date |
|--------|-------|-------------|
| Migrate high-read endpoints to read replicas to reduce primary DB load | Architecture Team | Mar 31 |
| Implement circuit breaker pattern on DB layer to shed load gracefully | Backend Team | Mar 31 |
| Establish traffic surge runbook + GameDay exercise | SRE Team | Mar 15 |

---

## Action Items

| # | Action | Owner | Priority | Due Date | Status |
|---|--------|-------|----------|----------|--------|
| 1 | Increase pool size to 100 in production config | Backend | P1 | Jan 27 | Open |
| 2 | Add CloudWatch alarm: `DBConnectionPoolUsage > 80%` | Platform | P1 | Jan 24 | Open |
| 3 | Add pool exhaustion runbook to on-call docs | On-Call Lead | P1 | Jan 24 | Open |
| 4 | Require engineering sign-off for marketing campaigns | Eng Manager | P1 | Jan 26 | Open |
| 5 | Implement pool auto-scaling | Backend | P2 | Feb 20 | Open |
| 6 | Add load test (5x traffic) to CI/CD | QA/DevOps | P2 | Feb 15 | Open |
| 7 | Migrate reads to RDS read replica | Architecture | P3 | Mar 31 | Open |
| 8 | Implement circuit breaker on DB layer | Backend | P3 | Mar 31 | Open |

---

## Lessons Learned

**What went well:**
- On-call engineer was paged quickly (< 5 min from alarm to page)
- RED + USE methodology identified root cause in under 30 minutes
- Fix was low-risk and applied without a deployment (config change)

**What went wrong:**
- No alarm existed for connection pool utilization
- Pool size was never load-tested beyond normal traffic
- Marketing and engineering had no coordination process for campaigns

**Key takeaway:** The incident was preventable. A single alarm on `DBConnectionPoolUsage > 80%` would have given 15+ minutes of warning before exhaustion. Add resource-level USE alarms for every critical dependency, not just infrastructure metrics.

---

## References

- [RED Method Analysis](./red-method-analysis.md)
- [USE Method Analysis](./use-method-analysis.md)
- CloudWatch Dashboard: `application-performance-dashboard`
- On-Call Runbook: `runbooks/db-connection-pool.md` *(to be created — Action Item #3)*
