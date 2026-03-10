# RED Method Analysis
**Incident:** High Latency Event — Jan 20, 2024, 14:00–15:00 UTC

---

## Rate (Traffic)

| Metric        | Normal Baseline | During Incident | Change  |
|---------------|-----------------|-----------------|---------|
| Requests/min  | 500             | 1,500           | +3x     |

**Finding:** Traffic tripled due to an unannounced marketing campaign.

---

## Errors

| Metric      | Normal Baseline | During Incident | Change  |
|-------------|-----------------|-----------------|---------|
| Error Rate  | 0.1%            | 5.0%            | +50x    |
| Error Type  | —               | HTTP 503/504    | Timeouts|

**Finding:** 50x increase in error rate, dominated by connection timeout errors.

---

## Duration (Latency)

| Metric       | Normal Baseline | During Incident | Change  |
|--------------|-----------------|-----------------|---------|
| P50 Latency  | 150ms           | 2,500ms         | +16x    |
| P95 Latency  | 300ms           | 5,000ms         | +16x    |
| P99 Latency  | 500ms           | 8,000ms         | +16x    |

**Finding:** Latency degraded uniformly across percentiles, indicating a systemic bottleneck, not outlier requests.

---

## Conclusion

All three RED signals are elevated simultaneously:
- Rate spike is the **trigger** (external cause)
- Errors and Duration are **symptoms** (internal effect)

Primary symptom: **16x latency increase**
Directs investigation toward a resource bottleneck — proceed to USE method.
