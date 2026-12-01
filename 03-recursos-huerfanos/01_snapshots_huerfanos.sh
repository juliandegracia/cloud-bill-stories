#!/usr/bin/env bash
set -euo pipefail
for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  vols=$(aws ec2 describe-volumes --region "$region" --query 'Volumes[].VolumeId' --output text)
  amis=$(aws ec2 describe-images --region "$region" --owners self \
         --query 'Images[].BlockDeviceMappings[].Ebs.SnapshotId' --output text)
  aws ec2 describe-snapshots --region "$region" --owner-ids self \
    --query 'Snapshots[].[SnapshotId,VolumeId,VolumeSize,StartTime]' --output text |
  while read -r snap vol size date; do
    [[ " $vols " == *" $vol "* ]] && continue      # el volumen sigue existiendo
    [[ " $amis " == *" $snap "* ]] && continue     # lo usa una AMI propia
    echo -e "$region\t$snap\t${size}GB\t$date"
  done
done
