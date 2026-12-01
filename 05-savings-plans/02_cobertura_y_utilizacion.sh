#!/usr/bin/env bash
set -euo pipefail
aws ce get-savings-plans-utilization --time-period Start=2026-10-01,End=2026-11-01 \
  --query 'Total.Utilization.UtilizationPercentage'

aws ce get-savings-plans-coverage --time-period Start=2026-10-01,End=2026-11-01 \
  --granularity MONTHLY --query 'SavingsPlansCoverages[0].Coverage.CoveragePercentage'

aws ce get-reservation-coverage --time-period Start=2026-10-01,End=2026-11-01 \
  --filter '{"Dimensions":{"Key":"SERVICE","Values":["Amazon Relational Database Service"]}}' \
  --query 'Total.CoverageHours.CoverageHoursPercentage'
