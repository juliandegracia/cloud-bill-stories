#!/usr/bin/env bash
set -euo pipefail
aws logs describe-log-groups \
  --query 'logGroups[?!retentionInDays].[logGroupName, storedBytes]' \
  --output text | sort -k2 -n -r | head -30
