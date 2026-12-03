#!/usr/bin/env bash
# Borra todo lo etiquetado lab=ebs-reinvent2026 en la región del laboratorio
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
F="Name=tag:lab,Values=ebs-reinvent2026"

INST=$(aws ec2 describe-instances --filters "$F" "Name=instance-state-name,Values=pending,running,stopping,stopped" \
       --query 'Reservations[].Instances[].InstanceId' --output text)
if [ -n "$INST" ]; then
  aws ec2 terminate-instances --instance-ids $INST >/dev/null
  aws ec2 wait instance-terminated --instance-ids $INST
fi
for v in $(aws ec2 describe-volumes --filters "$F" --query 'Volumes[].VolumeId' --output text); do
  aws ec2 detach-volume --volume-id "$v" --force >/dev/null 2>&1 || true
  aws ec2 wait volume-available --volume-ids "$v" || true
  aws ec2 delete-volume --volume-id "$v" && echo "borrado $v"
done
for s in $(aws ec2 describe-snapshots --owner-ids self --filters "$F" --query 'Snapshots[].SnapshotId' --output text); do
  aws ec2 delete-snapshot --snapshot-id "$s" && echo "borrado $s"
done
echo "Limpieza terminada. Comprueba en la consola que no queda nada con la etiqueta $LAB_TAG."
