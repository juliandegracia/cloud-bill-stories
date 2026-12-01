#!/usr/bin/env bash
set -euo pipefail
aws ec2 describe-instances --filters Name=instance-state-name,Values=running \
  --query 'Reservations[].Instances[].[InstanceType, Tags[?Key==`Name`]|[0].Value]' \
  --output text | sort | uniq -c | sort -rn | head -20
