#!/usr/bin/env bash
# ============================================================
# CloudWatch Investigation Script — RED + USE Method
# Usage: Edit the variables at the top, then run each section.
# ============================================================

# ---- CONFIGURE THESE FOR YOUR ENVIRONMENT ------------------
ALB_NAME="app/your-alb-name/abc123def456"   # from EC2 > Load Balancers > ARN suffix
INSTANCE_ID="i-0123456789abcdef0"
START_TIME="2024-01-20T14:00:00Z"
END_TIME="2024-01-20T15:00:00Z"
PERIOD=300   # 5-minute intervals
REGION="eu-central-1"
OUTPUT_DIR="./analysis"
# ------------------------------------------------------------

mkdir -p "$OUTPUT_DIR"

echo "=================================================="
echo "RED METHOD INVESTIGATION"
echo "=================================================="

# ----------------------------------------------------------
# RATE — How many requests per interval?
# ----------------------------------------------------------
echo ""
echo ">>> [RED] Rate: Fetching request count from ALB..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/ApplicationELB \
  --metric-name RequestCount \
  --dimensions Name=LoadBalancer,Value="$ALB_NAME" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Sum \
  --output table

# ----------------------------------------------------------
# ERRORS — How many 5XX errors? What's the error rate?
# ----------------------------------------------------------
echo ""
echo ">>> [RED] Errors: Fetching 5XX count from ALB..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/ApplicationELB \
  --metric-name HTTPCode_Target_5XX_Count \
  --dimensions Name=LoadBalancer,Value="$ALB_NAME" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Sum \
  --output table

# Error rate = (5XX count / RequestCount) * 100
# Calculate manually or pipe to jq for automation.

# ----------------------------------------------------------
# DURATION — How slow are responses?
# ----------------------------------------------------------
echo ""
echo ">>> [RED] Duration: Fetching P95 response time from ALB..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --dimensions Name=LoadBalancer,Value="$ALB_NAME" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --extended-statistics p95 p99 \
  --output table

echo ""
echo "=================================================="
echo "USE METHOD INVESTIGATION"
echo "=================================================="

# ----------------------------------------------------------
# CPU — Utilization, Saturation (no direct CW saturation
#       metric; use load average from CW Agent if installed)
# ----------------------------------------------------------
echo ""
echo ">>> [USE] CPU Utilization..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value="$INSTANCE_ID" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average Maximum \
  --output table

# ----------------------------------------------------------
# MEMORY — Requires CloudWatch Agent installed on instance
# ----------------------------------------------------------
echo ""
echo ">>> [USE] Memory Usage (requires CW Agent)..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace CWAgent \
  --metric-name mem_used_percent \
  --dimensions Name=InstanceId,Value="$INSTANCE_ID" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average Maximum \
  --output table

# ----------------------------------------------------------
# DISK I/O — Read/Write ops per second
# ----------------------------------------------------------
echo ""
echo ">>> [USE] Disk Read Ops..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/EC2 \
  --metric-name DiskReadOps \
  --dimensions Name=InstanceId,Value="$INSTANCE_ID" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average \
  --output table

# ----------------------------------------------------------
# NETWORK — Bytes in/out, packet errors
# ----------------------------------------------------------
echo ""
echo ">>> [USE] Network In..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/EC2 \
  --metric-name NetworkIn \
  --dimensions Name=InstanceId,Value="$INSTANCE_ID" \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average \
  --output table

# ----------------------------------------------------------
# DB CONNECTION POOL — Custom metric (must be published
# by your application using PutMetricData)
# ----------------------------------------------------------
echo ""
echo ">>> [USE] DB Connection Pool Usage (custom metric)..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace Application \
  --metric-name DBConnectionPoolUsage \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average Maximum \
  --output table

# ----------------------------------------------------------
# RDS — If using RDS, these are built-in metrics
# ----------------------------------------------------------
echo ""
echo ">>> [USE] RDS DatabaseConnections..."
# Replace DB_INSTANCE_ID with your RDS instance identifier
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/RDS \
  --metric-name DatabaseConnections \
  --dimensions Name=DBInstanceIdentifier,Value=your-db-instance-id \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average Maximum \
  --output table

echo ""
echo ">>> [USE] RDS FreeableMemory..."
aws cloudwatch get-metric-statistics \
  --region "$REGION" \
  --namespace AWS/RDS \
  --metric-name FreeableMemory \
  --dimensions Name=DBInstanceIdentifier,Value=your-db-instance-id \
  --start-time "$START_TIME" \
  --end-time "$END_TIME" \
  --period "$PERIOD" \
  --statistics Average Minimum \
  --output table

echo ""
echo "Investigation complete. Review output above and cross-reference"
echo "with your application logs for connection timeout messages."
