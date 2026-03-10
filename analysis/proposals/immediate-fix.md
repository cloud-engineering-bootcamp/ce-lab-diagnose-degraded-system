# Immediate Fix Proposal

## Problem

Database connection pool exhausted (max: 20 connections).
Under 3x traffic spike, all connections were consumed and incoming requests queued,
causing cascading latency and timeouts.

## Solution

Increase connection pool size to 50 and reduce connection timeout to fail fast.

## Implementation

```python
# config/database.py

# Before
DB_CONNECTION_POOL_SIZE = 20
DB_CONNECTION_POOL_TIMEOUT = 5000  # ms — long wait, threads pile up

# After
DB_CONNECTION_POOL_SIZE = 50
DB_CONNECTION_POOL_MAX_OVERFLOW = 10   # allow short bursts up to 60 total
DB_CONNECTION_POOL_TIMEOUT = 3000      # ms — fail faster, free threads sooner
```

## Verification Checklist

- [ ] Connection pool utilization drops below 80% under current traffic
- [ ] P95 latency returns to baseline (< 400ms)
- [ ] Error rate drops below 0.5%
- [ ] No memory alarms triggered (each connection uses ~2MB RAM)

Expected results after fix:
- Latency P95: 5,000ms → ~400ms (within 5 minutes)
- Error rate: 5.0% → ~0.2%
- Pool utilization: 100% → ~60% (healthy headroom at 3x traffic)

## Risk Assessment

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| Memory increase | Low | Low | +60MB RAM for 30 extra connections — well within capacity |
| DB server max_connections exceeded | Low | Medium | Verify DB `max_connections` setting first |
| Masking a deeper issue | Low | Low | CPU/memory confirmed normal; this IS the root cause |

**Overall risk: Low** — this is a configuration change, not a code deployment.

## Rollback

If memory issues appear or DB server reports too many connections:

```python
DB_CONNECTION_POOL_SIZE = 20  # revert to original
```

No restart required if using a config-reload mechanism; otherwise rolling restart.
