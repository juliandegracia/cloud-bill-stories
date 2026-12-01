#!/usr/bin/env bash
set -euo pipefail
START=$(date -u -d '30 days ago' +%FT%TZ); END=$(date -u +%FT%TZ)
for lg in $(aws logs describe-log-groups --query 'logGroups[].logGroupName' --output text); do
  b=$(aws cloudwatch get-metric-statistics --namespace AWS/Logs --metric-name IncomingBytes \
      --dimensions Name=LogGroupName,Value="$lg" --start-time "$START" --end-time "$END" \
      --period 2592000 --statistics Sum --query 'Datapoints[0].Sum' --output text)
  [[ "$b" == "None" ]] && b=0
  echo "$b $lg"
done | sort -n -r | head -20 | awk '{printf "%8.1f GB  ~$%6.0f/mes  %s\n", $1/1e9, $1/1e9*0.57, $2}'
