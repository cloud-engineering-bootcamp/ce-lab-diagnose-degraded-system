# Prevention Plan

## Monitoring

Maintain CloudWatch monitoring for:

- RequestCount
- HTTPCode_Target_5XX_Count
- TargetResponseTime P95/P99
- CPUUtilization
- mem_used_percent
- disk_used_percent
- HealthyHostCount
- UnHealthyHostCount

## Alerting

Implement warning and critical alerts based on measured application baselines.

Alerts should be actionable and tied to user impact or impending resource saturation.

## Load Testing

Perform repeatable load tests before major releases and expected traffic events.

Test:

1. normal traffic;
2. expected peak traffic;
3. traffic above expected peak;
4. recovery after load removal.

## Capacity Planning

Review:

- normal CPU usage;
- peak CPU usage;
- available compute headroom;
- request growth;
- latency trends.

## Architecture

Move from one EC2 application instance toward horizontally scalable application capacity behind the existing Application Load Balancer.

## Operations

Maintain:

- incident runbook;
- dashboard guide;
- alarm response procedure;
- RCA process;
- documented application startup using systemd.
