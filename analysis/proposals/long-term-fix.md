# Long-term Fix Proposal

## Problem

A static connection pool cannot adapt to variable traffic.
Any sustained traffic spike beyond the pool's capacity will exhaust it again,
regardless of the current pool size.

## Solution

Implement a dynamic connection pool that scales based on observed request rate,
combined with infrastructure-level connection management via RDS Proxy.

---

## Implementation — Dynamic Connection Pool

```python
# connection_pool.py

import boto3
import threading
import logging

logger = logging.getLogger(__name__)


class DynamicConnectionPool:
    """
    Scales DB connection pool size based on current traffic.
    Publishes pool metrics to CloudWatch for monitoring.
    """

    def __init__(self):
        self.min_connections = 20
        self.max_connections = 100
        self.current_size = 20
        self.requests_per_connection = 20  # target: 20 req per connection
        self._lock = threading.Lock()
        self._cw = boto3.client("cloudwatch", region_name="eu-central-1")

    def scale_based_on_traffic(self, current_rps: float) -> None:
        """Adjust pool size to match current request rate."""
        target = int(current_rps / self.requests_per_connection)
        target = max(self.min_connections, min(target, self.max_connections))

        with self._lock:
            if target > self.current_size:
                self._expand_pool(target)
            elif target < self.current_size * 0.7:
                # Only shrink if utilization has dropped significantly (avoid flapping)
                self._shrink_pool(target)

    def _expand_pool(self, target: int) -> None:
        logger.info(f"Expanding pool: {self.current_size} → {target}")
        # Add connections to pool (implementation depends on your DB driver)
        self.current_size = target
        self._publish_metric("ConnectionPoolSize", target)

    def _shrink_pool(self, target: int) -> None:
        logger.info(f"Shrinking pool: {self.current_size} → {target}")
        # Drain idle connections gracefully
        self.current_size = target
        self._publish_metric("ConnectionPoolSize", target)

    def _publish_metric(self, name: str, value: float) -> None:
        """Send pool size to CloudWatch for dashboards and alarms."""
        try:
            self._cw.put_metric_data(
                Namespace="Application",
                MetricData=[{
                    "MetricName": name,
                    "Value": value,
                    "Unit": "Count",
                }],
            )
        except Exception as e:
            logger.warning(f"Failed to publish metric {name}: {e}")


# Usage — call this from your request rate monitor (e.g. every 30 seconds)
pool = DynamicConnectionPool()
pool.scale_based_on_traffic(current_rps=75)  # 75 rps → target 4 connections (min 20)
pool.scale_based_on_traffic(current_rps=800) # 800 rps → target 40 connections
```

---

## Implementation — Infrastructure Layer (RDS Proxy)

RDS Proxy sits between your application and RDS, maintaining a persistent connection
pool at the infrastructure level. This removes connection management from application code.

```hcl
# terraform/rds_proxy.tf

resource "aws_db_proxy" "main" {
  name                   = "app-db-proxy"
  debug_logging          = false
  engine_family          = "POSTGRESQL"
  idle_client_timeout    = 1800
  require_tls            = true
  role_arn               = aws_iam_role.rds_proxy.arn
  vpc_subnet_ids         = var.private_subnet_ids
  vpc_security_group_ids = [aws_security_group.rds_proxy.id]

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = "DISABLED"
    secret_arn  = aws_secretsmanager_secret.db_credentials.arn
  }
}

resource "aws_db_proxy_default_target_group" "main" {
  db_proxy_name = aws_db_proxy.main.name

  connection_pool_config {
    connection_borrow_timeout    = 120
    max_connections_percent      = 80   # use max 80% of DB's max_connections
    max_idle_connections_percent = 50
  }
}
```

**Benefits of RDS Proxy:**
- Multiplexes thousands of app connections onto a smaller set of DB connections
- Handles connection failover automatically during RDS maintenance
- No application code changes required

---

## Monitoring

Add these CloudWatch alarms after deploying:

```python
# cloudwatch_alarms.py (or via Terraform/CDK)

import boto3

cw = boto3.client("cloudwatch")

alarms = [
    {
        "AlarmName": "DBConnectionPool-High-Utilization",
        "MetricName": "DBConnectionPoolUsage",
        "Threshold": 80.0,
        "ComparisonOperator": "GreaterThanThreshold",
        "EvaluationPeriods": 2,
        "Description": "Warn at 80% — gives time to react before exhaustion at 100%",
    },
    {
        "AlarmName": "DBConnectionPool-Size-Tracking",
        "MetricName": "ConnectionPoolSize",
        "Threshold": 90.0,
        "ComparisonOperator": "GreaterThanThreshold",
        "EvaluationPeriods": 1,
        "Description": "Alert if dynamic pool approaches max_connections ceiling",
    },
]

for alarm in alarms:
    cw.put_metric_alarm(
        AlarmName=alarm["AlarmName"],
        Namespace="Application",
        MetricName=alarm["MetricName"],
        Statistic="Average",
        Period=300,
        Threshold=alarm["Threshold"],
        ComparisonOperator=alarm["ComparisonOperator"],
        EvaluationPeriods=alarm["EvaluationPeriods"],
        AlarmDescription=alarm["Description"],
        AlarmActions=["arn:aws:sns:eu-central-1:123456789:on-call-alerts"],
        TreatMissingData="notBreaching",
    )
```

---

## Testing Plan

| Test | Traffic Level | Expected Pool Size | Pass Criteria |
|------|--------------|--------------------|---------------|
| Baseline | 500 req/min | 20–25 connections | Utilization < 50% |
| Normal peak | 1,000 req/min | 40–50 connections | Utilization < 70% |
| Surge | 2,000 req/min | 80–100 connections | No errors, P95 < 500ms |
| Scale-down | 200 req/min | 20 connections | Pool shrinks within 5 min |
| Connection leak | Injected | Should not exceed max | Alarm fires, leak detected |

Run load tests using k6 or Locust before go-live:

```bash
# k6 load test — 5x normal traffic ramp
k6 run --vus 500 --duration 10m load-test.js
```

---

## Benefits Summary

| Benefit | Impact |
|---------|--------|
| Handles traffic spikes automatically | No more manual intervention during incidents |
| Reduces cost at low traffic | Fewer idle connections held open |
| Alarms give early warning | 15+ min notice before exhaustion |
| RDS Proxy reduces DB load | Multiplexes connections, handles failover |
