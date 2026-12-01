#!/usr/bin/env bash
# Paso 2: bytes procesados por cada NAT Gateway en los últimos N días y coste estimado.
# Uso: ./02_cloudwatch_nat_bytes.sh [dias=30] [precio_gb=0.048]
set -euo pipefail
DAYS="${1:-30}"
PRICE_GB="${2:-0.048}"   # eu-west-1 on-demand, referencia oct-2026. Verifica en la calculadora.
START=$(date -u -d "$DAYS days ago" +%FT%TZ)
END=$(date -u +%FT%TZ)
PERIOD=$((DAYS*86400))

printf '%-24s %12s %12s\n' "NAT Gateway" "GB/${DAYS}d" "~USD/mes"
for nat in $(aws ec2 describe-nat-gateways --filter Name=state,Values=available \
             --query 'NatGateways[].NatGatewayId' --output text); do
  total=0
  for metric in BytesOutToDestination BytesInFromSource; do
    v=$(aws cloudwatch get-metric-statistics \
      --namespace AWS/NATGateway --metric-name "$metric" \
      --dimensions Name=NatGatewayId,Value="$nat" \
      --start-time "$START" --end-time "$END" \
      --period "$PERIOD" --statistics Sum \
      --query 'Datapoints[0].Sum' --output text)
    [[ "$v" == "None" || -z "$v" ]] && v=0
    total=$(echo "$total + $v" | bc -l)
  done
  gb=$(echo "$total / 1000000000" | bc -l)
  usd=$(echo "$gb * $PRICE_GB * 30 / $DAYS" | bc -l)
  printf '%-24s %12.1f %12.0f\n' "$nat" "$gb" "$usd"
done
