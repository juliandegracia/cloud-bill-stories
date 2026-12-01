#!/usr/bin/env bash
set -euo pipefail
aws ce create-anomaly-monitor --anomaly-monitor \
  '{"MonitorName":"por-servicio","MonitorType":"DIMENSIONAL","MonitorDimension":"SERVICE"}'

aws ce create-anomaly-subscription --anomaly-subscription '{
  "SubscriptionName":"finops-diario",
  "MonitorArnList":["<ARN_DEL_MONITOR>"],
  "Subscribers":[{"Type":"EMAIL","Address":"finops@example.com"}],
  "Frequency":"DAILY",
  "ThresholdExpression":{"Dimensions":{"Key":"ANOMALY_TOTAL_IMPACT_ABSOLUTE","Values":["100"],"MatchOptions":["GREATER_THAN_OR_EQUAL"]}}
}'
