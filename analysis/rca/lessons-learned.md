# Lessons Learned
**Incident:** INC-2024-0120-001 — DB Connection Pool Exhaustion
**Review Date:** Jan 21, 2024

---

## Technical Lessons

### 1. Monitor resource pools, not just infrastructure
CPU, memory, and disk alarms exist by default in CloudWatch.
Custom resources — connection pools, thread pools, queue depths — do not.
If you own it in code, you must instrument it.

**Action:** Add custom CloudWatch metrics for every finite resource the application manages.

### 2. RED → USE is the correct investigation order
- RED tells you the *service* is degraded (rate, errors, duration all elevated)
- USE tells you *which resource* is the bottleneck (utilization + saturation + errors)

Jumping directly to log trawling or guessing without a framework wastes time.
In this incident, the root cause was identified in under 30 minutes because the methodology was followed.

**Action:** Add RED/USE investigation checklist to all on-call runbooks.

### 3. Correlation across signals eliminates guesses
Traffic spike + latency spike + connection pool at 100% — three signals pointing at the same time and same resource. That's not coincidence. Always cross-reference timestamps.

CPU and memory stayed normal throughout. That single observation ruled out
a dozen possible causes in seconds.

**Action:** Build dashboards that show rate, latency, error rate, and key resource metrics on a single view with aligned time axes.

### 4. Fail-fast timeouts reduce blast radius
The original 5,000ms connection timeout meant each stuck thread held a connection
slot for 5 full seconds before releasing it. Lowering to 3,000ms reduced queue depth
faster after the fix was applied.

**Action:** Set connection timeouts aggressively. A fast failure is better than a slow cascade.

---

## Process Lessons

### 1. Marketing and engineering must coordinate on campaigns
A 3x traffic spike was entirely predictable. It was unpredicted only because the team
that caused it didn't know to notify the team that would feel it.

**Action:** Require engineering sign-off (or at minimum notification) for any campaign
expected to drive >20% traffic increase. Formalize this in the release process.

### 2. Capacity planning is not optional
The connection pool was sized once during initial setup and never revisited.
No load test was ever run at more than 1.2x normal traffic.

**Action:** Quarterly capacity reviews + mandatory load test at 5x baseline before
any major campaign or product launch.

### 3. Runbooks must exist before incidents, not after
When the incident occurred, there was no runbook for connection pool exhaustion.
The engineer had to reason from scratch about what to check and what to change.

**Action:** Every known failure mode gets a runbook. Write them during calm periods.

---

## Cultural Lessons

### 1. Blameless RCAs produce better outcomes
This incident was caused by a process gap, not by individual error.
No one chose to skip load testing or notification out of malice.
Focusing blame on a person would have obscured the real fix (process change)
and discouraged future honest reporting.

**Principle:** Ask "what allowed this to happen?" not "who caused this?"

### 2. Document everything during the incident, not after
Timeline reconstruction is difficult. The timestamps in this RCA were estimated
because no one was keeping notes during the incident.

**Action:** Designate an incident scribe role. That person does nothing but
write timestamped notes in the incident Slack thread.

### 3. Action items must be tracked to completion
Post-mortems that generate action items no one follows up on breed cynicism.
Every action item in this RCA has an owner, a due date, and will be reviewed
in the next team retrospective.

**Principle:** An RCA without closed action items is just a story.

---

## What Would We Do Differently?

| Situation | What Happened | What We'd Do Instead |
|-----------|--------------|----------------------|
| Campaign launch | Marketing launched without notifying engineering | Engineering notified 1 week in advance; capacity review completed |
| Connection pool sizing | Set once, never reviewed | Load tested quarterly; sized for 5x normal traffic |
| Pool monitoring | No alarm existed | Alarm at 80% utilization with runbook attached |
| Incident response | No runbook; engineer reasoned from scratch | Runbook followed; root cause found in < 15 min |
| Timeout settings | 5,000ms — slow failure | 3,000ms — fast failure, shorter queue buildup |

---

## Summary

The incident was preventable at three separate points:
1. **Before the campaign** — capacity planning + engineering sign-off
2. **Before it became critical** — alarm at 80% pool utilization
3. **During the incident** — runbook would have cut resolution time in half

All three prevention opportunities are now covered by the action items in the RCA.
