#!/usr/bin/env bash
set -euo pipefail
aws ce get-cost-and-usage --time-period Start=2026-08-01,End=2026-10-01 \
  --granularity MONTHLY --metrics UnblendedCost \
  --filter '{"Dimensions":{"Key":"SERVICE","Values":["AWS Database Migration Service"]}}' \
  --group-by Type=DIMENSION,Key=USAGE_TYPE \
  --query 'ResultsByTime[].[TimePeriod.Start, Groups[].[Keys[0],Metrics.UnblendedCost.Amount]]' \
  --output json
