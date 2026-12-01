#!/usr/bin/env bash
set -euo pipefail
START=$(date -u -d '30 days ago' +%FT%TZ); END=$(date -u +%FT%TZ)
for t in $(aws dynamodb list-tables --query 'TableNames[]' --output text); do
  r=$(aws cloudwatch get-metric-statistics --namespace AWS/DynamoDB \
      --metric-name ConsumedReadCapacityUnits --dimensions Name=TableName,Value="$t" \
      --start-time "$START" --end-time "$END" --period 2592000 --statistics Sum \
      --query 'Datapoints[0].Sum' --output text)
  [[ "$r" == "None" || "$r" == "0.0" ]] && echo "Sin lecturas en 30 días: $t"
done
