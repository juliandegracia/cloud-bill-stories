#!/usr/bin/env bash
set -euo pipefail
for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  aws ec2 describe-addresses --region "$region" \
    --query 'Addresses[?AssociationId==null].[PublicIp,AllocationId]' --output text |
  sed "s/^/$region\t/"
done
