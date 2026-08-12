# Root Cause Analysis: High Latency Incident
 
## Executive Summary
 
**Incident:** API latency increased from 300ms (P95) to 5,000ms (P95)  
**Impact:** 5,000 users experienced slow page loads, 5% error rate  
**Duration:** 60 minutes (14:00-15:00 UTC, Jan 20, 2024)  
**Root Cause:** Database connection pool exhaustion  
**Status:** Resolved
 
## Timeline
 
| Time (UTC) | Event |
|------------|-------|
| 14:00 | CloudWatch alarm triggered: High latency detected |
| 14:05 | On-call engineer paged |
| 14:10 | Investigation started using RED method |
| 14:15 | Confirmed elevated error rate and latency |
| 14:20 | USE method applied to resources |
| 14:25 | Identified DB connection pool at 100% utilization |
| 14:30 | ROOT CAUSE: Connection pool exhausted (max 20) |
| 14:35 | Immediate fix: Increased pool size to 50 |
| 14:40 | Service began recovering |
| 14:50 | Latency returned to normal |
| 15:00 | Incident closed |
 
## Root Cause
 
**Problem:** Database connection pool exhausted
 
**Why it happened:**
1. Marketing campaign launched without engineering notification
2. Traffic increased 3x (500 → 1,500 requests/min)
3. Connection pool sized for normal load (20 connections)
4. No auto-scaling configured for connection pool
5. Requests queued waiting for connections
6. Timeouts and errors increased
 
**Evidence:**
- CloudWatch metric: DBConnectionPoolUsage at 100%
- Application logs: "connection timeout" errors
- Traffic spike correlates with latency spike
- CPU and memory remained normal (not a resource issue)
 
## Impact
 
**Users Affected:** ~5,000 users
**Duration:** 60 minutes
**Revenue Impact:** Estimated $2,500 (based on average order value)
**Error Rate:** 5% (250 failed requests)
 
**Severity:** P1 (Critical) - Service degraded but not completely down
 
## Resolution
 
### Immediate Fix (14:35)
```python
# Increased database connection pool
DB_CONNECTION_POOL_SIZE = 50  # Was: 20
```
 
### Verification
- Latency P95 dropped from 5,000ms to 400ms within 5 minutes
- Error rate decreased from 5% to 0.2%
- Connection pool utilization: 60% (healthy headroom)
 
## Lessons Learned
 
### What Went Well ✅
- Alerts triggered immediately (within 1 minute)
- On-call engineer responded quickly (5 minutes)
- Systematic RED/USE methodology led to root cause
- Clear monitoring data available
- Mitigation applied quickly (10 minutes to identify, 5 to fix)
 
### What Went Wrong ❌
- No capacity planning for marketing campaigns
- Connection pool not monitored (no alerts)
- No auto-scaling configured
- Lack of communication between marketing and engineering
- No load testing performed
 
## Action Items
 
### Immediate (Week 1)
- [x] Increase connection pool to 50 (DONE)
- [ ] Add CloudWatch alarm for connection pool > 80% (Owner: Sarah, Due: Jan 25)
- [ ] Document connection pool sizing (Owner: Mike, Due: Jan 22)
 
### Short-term (Month 1)
- [ ] Implement auto-scaling for connection pool (Owner: Mike, Due: Feb 5)
- [ ] Load test with 5x normal traffic (Owner: Team, Due: Feb 10)
- [ ] Create runbook for connection pool issues (Owner: Alex, Due: Jan 30)
 
### Long-term (Quarter 1)
- [ ] Establish engineering review process for marketing campaigns (Owner: Manager, Due: Feb 15)
- [ ] Implement capacity planning framework (Owner: Team, Due: Mar 1)
- [ ] Add auto-scaling dashboard widget (Owner: Sarah, Due: Feb 5)
 
## Prevention
 
**How to prevent recurrence:**
 
1. **Monitoring:** Alert on connection pool > 80%
2. **Auto-scaling:** Dynamically adjust pool size based on traffic
3. **Communication:** Require engineering sign-off on campaigns
4. **Load Testing:** Test at 3-5x normal traffic before campaigns
5. **Capacity Planning:** Quarterly capacity review meetings
 
## References
 
- CloudWatch Dashboard: [Link]
- Incident Slack Thread: [Link]
- Runbook: [Link]
- Related Incidents: None