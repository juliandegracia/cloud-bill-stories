#!/usr/bin/env bash
# Snapshots propios cuyo volumen de origen ya no existe y que no usa ninguna AMI propia.
# Recorre todas las regiones habilitadas en la cuenta.
# Uso: ./01_snapshots_huerfanos.sh > snapshots_huerfanos.tsv
#
# Las AMIs deshabilitadas no aparecen por defecto en describe-images: sin
# --include-disabled, sus snapshots saldrían como huérfanos (y AWS no deja borrar
# el snapshot raíz de una AMI registrada, aunque esté deshabilitada).
set -euo pipefail

echo -e "region\tsnapshot\ttamano\tfecha\tdescripcion"
for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  vols=$(aws ec2 describe-volumes --region "$region" --query 'Volumes[].VolumeId' --output text)
  amis=$(aws ec2 describe-images --region "$region" --owners self --include-disabled \
         --query 'Images[].BlockDeviceMappings[].Ebs.SnapshotId' --output text)
  aws ec2 describe-snapshots --region "$region" --owner-ids self \
    --query 'Snapshots[].[SnapshotId,VolumeId,VolumeSize,StartTime,Description]' --output text |
  while IFS=$'\t' read -r snap vol size date desc; do
    [[ -z "$snap" ]] && continue
    [[ " $vols " == *" $vol "* ]] && continue      # el volumen sigue existiendo
    [[ " $amis " == *" $snap "* ]] && continue     # lo usa una AMI propia, activa o deshabilitada
    echo -e "$region\t$snap\t${size}GB\t$date\t$desc"
  done
done
