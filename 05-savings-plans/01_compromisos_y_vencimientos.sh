#!/usr/bin/env bash
set -euo pipefail
aws savingsplans describe-savings-plans --states active \
  --query 'savingsPlans[].[savingsPlanType,commitment,paymentOption,end]' \
  --output table

aws elasticache describe-reserved-cache-nodes \
  --query 'ReservedCacheNodes[].[ReservedCacheNodeId,CacheNodeType,StartTime,Duration,State]' \
  --output table

aws rds describe-reserved-db-instances \
  --query 'ReservedDBInstances[].[ReservedDBInstanceId,DBInstanceClass,StartTime,Duration,State]' \
  --output table
