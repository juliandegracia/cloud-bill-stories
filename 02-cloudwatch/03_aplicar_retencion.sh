#!/usr/bin/env bash
set -euo pipefail
for lg in $(aws logs describe-log-groups \
            --query 'logGroups[?!retentionInDays].logGroupName' --output text); do
  aws logs put-retention-policy --log-group-name "$lg" --retention-in-days 90
done
