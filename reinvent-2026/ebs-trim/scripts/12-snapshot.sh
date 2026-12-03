#!/usr/bin/env bash
# Snapshot de ambos volúmenes del Lab A. Uso: $0 <etiqueta-paso>
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
source "$STATE_DIR/trim.env"
STEP="${1:?indica la etiqueta del paso, p.ej. s1-20GB}"

for role in notrim trim; do
  vol_var="VOL_${role^^}"; vol="${!vol_var}"
  snap=$(aws ec2 create-snapshot --volume-id "$vol" --description "lab $STEP $role" \
    --tag-specifications "ResourceType=snapshot,Tags=[{Key=lab,Value=ebs-reinvent2026},{Key=step,Value=$STEP},{Key=role,Value=$role}]" \
    --query SnapshotId --output text)
  echo "$STEP,$role,$snap" >> "$STATE_DIR/snaps.csv"
  echo "$role → $snap"
done
echo "Esperando a que terminen…"
aws ec2 wait snapshot-completed --snapshot-ids $(tail -2 "$STATE_DIR/snaps.csv" | cut -d, -f3)
echo "Snapshots de $STEP completados."
