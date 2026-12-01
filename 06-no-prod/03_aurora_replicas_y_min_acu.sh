#!/usr/bin/env bash
set -euo pipefail
aws rds describe-db-clusters \
  --query 'DBClusters[].[DBClusterIdentifier, length(DBClusterMembers), ServerlessV2ScalingConfiguration.MinCapacity]' \
  --output table
