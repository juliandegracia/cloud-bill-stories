#!/usr/bin/env bash
# Snapshots que quedaron al desregistrar una AMI.
# Al desregistrar una AMI, sus snapshots no se borran salvo que se pida expresamente.
# El snapshot conserva la descripción "Created by CreateImage(i-...) for ami-...",
# que permite saber de qué AMI venía. Este script lista los que apuntan a una AMI
# que ya no existe (ni activa ni deshabilitada).
# Uso: ./04_snapshots_amis_desregistradas.sh > snapshots_amis_desregistradas.tsv
#
# Nota: una AMI desregistrada que está en la Papelera de reciclaje (Recycle Bin)
# no aparece en describe-images. Revisa la papelera antes de borrar sus snapshots.
set -euo pipefail

echo -e "region\tsnapshot\ttamano\tfecha\tami_desregistrada"
for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  amis=$(aws ec2 describe-images --region "$region" --owners self --include-disabled \
         --query 'Images[].ImageId' --output text)
  aws ec2 describe-snapshots --region "$region" --owner-ids self \
    --filters 'Name=description,Values=Created by CreateImage*' \
    --query 'Snapshots[].[SnapshotId,VolumeSize,StartTime,Description]' --output text |
  while IFS=$'\t' read -r snap size date desc; do
    [[ -z "$snap" ]] && continue
    ami=$(grep -oE 'ami-[[:alnum:]]+' <<< "$desc" | head -1 || true)
    [[ -z "$ami" ]] && continue
    [[ " $amis " == *" $ami "* ]] && continue      # la AMI sigue registrada
    echo -e "$region\t$snap\t${size}GB\t$date\t$ami"
  done
done
