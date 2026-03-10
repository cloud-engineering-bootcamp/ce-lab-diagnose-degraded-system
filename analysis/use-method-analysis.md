# USE Method Analysis
**Incident:** High Latency Event — Jan 20, 2024, 14:00–15:00 UTC

---

## CPU

| Metric      | Value        | Status |
|-------------|--------------|--------|
| Utilization | 45% average  | OK     |
| Saturation  | Load avg 2.0 | OK     |
| Errors      | None         | OK     |

**Status: NORMAL** — CPU is not the bottleneck.

---

## Memory

| Metric      | Value          | Status |
|-------------|----------------|--------|
| Utilization | 70% used       | OK     |
| Saturation  | No swap usage  | OK     |
| Errors      | None           | OK     |

**Status: NORMAL** — Memory pressure is not the bottleneck.

---

## Disk I/O

| Metric      | Value             | Status |
|-------------|-------------------|--------|
| Utilization | 20% throughput    | OK     |
| Saturation  | No I/O wait spike | OK     |
| Errors      | None              | OK     |

**Status: NORMAL** — Disk is not the bottleneck.

---

## Network

| Metric      | Value             | Status |
|-------------|-------------------|--------|
| Utilization | 30% bandwidth     | OK     |
| Saturation  | No packet drops   | OK     |
| Errors      | None              | OK     |

**Status: NORMAL** — Network is not the bottleneck.

---

## Database Connection Pool

| Metric      | Value                              | Status      |
|-------------|------------------------------------|-------------|
| Utilization | 100% (20/20 connections used)      | EXHAUSTED   |
| Saturation  | Requests queuing for connections   | SATURATED   |
| Errors      | Connection timeout errors in logs  | ERRORS      |

**Status: CRITICAL** — Connection pool fully exhausted.

---

## Conclusion

By process of elimination:
- CPU, Memory, Disk, Network → all NORMAL
- Database Connection Pool → **EXHAUSTED on all three USE dimensions**

**ROOT CAUSE IDENTIFIED: Database connection pool exhaustion**

The pool was sized for normal load (20 connections) and could not serve a 3x traffic spike.
Each queued request held its thread alive waiting for a connection, causing cascading latency.
