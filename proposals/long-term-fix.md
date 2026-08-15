# Long-Term Fix Proposal

## Problem

The application currently depends on a single EC2 instance and therefore has limited compute headroom and no horizontal application-level redundancy.

## Proposed Architecture

Use:

Client
→ Application Load Balancer
→ Auto Scaling Group
→ Multiple EC2 application instances

## Scaling Strategy

Introduce CPU- and/or latency-based scaling.

Example engineering targets:

- scale out when sustained CPU utilization exceeds an established safe threshold;
- monitor P95 response latency;
- maintain sufficient minimum application capacity;
- scale in only after utilization remains safely below the scale-out threshold.

Exact thresholds should be selected from measured production baselines rather than arbitrary values.

## Additional Improvements

- Establish normal traffic and CPU baselines.
- Load-test before significant releases.
- Monitor CPU, memory, disk, error rate and latency.
- Add warning and critical CloudWatch alarms.
- Monitor EC2 CPU credits for burstable T-series instances.
- Define latency SLOs.
- Keep the application managed by systemd or another production process manager.

## Benefits

- Increased service availability
- Better response to traffic spikes
- Reduced single-instance bottleneck
- Better capacity headroom
- Faster operational response
