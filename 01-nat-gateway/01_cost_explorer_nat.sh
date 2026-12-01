#!/usr/bin/env bash
# Paso 1: coste de NAT Gateway por cuenta y tipo de uso en un mes.
# Uso: ./01_cost_explorer_nat.sh 2026-03-01 2026-04-01 [umbral_usd]
set -euo pipefail
START="${1:?Fecha inicio YYYY-MM-DD}"
END="${2:?Fecha fin YYYY-MM-DD (exclusiva)}"
MIN="${3:-20}"

aws ce get-cost-and-usage \
  --time-period Start="$START",End="$END" \
  --granularity MONTHLY \
  --metrics UnblendedCost UsageQuantity \
  --group-by Type=DIMENSION,Key=LINKED_ACCOUNT Type=DIMENSION,Key=USAGE_TYPE \
  --filter '{"Dimensions":{"Key":"USAGE_TYPE_GROUP","Values":["EC2: NAT Gateway - Data Processed","EC2: NAT Gateway - Running Hours"]}}' \
  --query "ResultsByTime[0].Groups[?Metrics.UnblendedCost.Amount>\`$MIN\`].[Keys[0],Keys[1],Metrics.UnblendedCost.Amount,Metrics.UsageQuantity.Amount]" \
  --output table
