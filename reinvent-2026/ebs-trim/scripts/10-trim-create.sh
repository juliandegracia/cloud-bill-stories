#!/usr/bin/env bash
# Lab A: instancia + dos volúmenes gp3 de 50 GB (uno sin TRIM, otro con TRIM)
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
require TRIM_FLAGS

AMI=$(aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
      --query Parameter.Value --output text)

INSTANCE_ID=$(aws ec2 run-instances --image-id "$AMI" --instance-type "$INSTANCE_TYPE" \
  --subnet-id "$SUBNET_A" --iam-instance-profile Name="$INSTANCE_PROFILE" \
  --tag-specifications "$(tagspec instance lab-trim)" \
  --query 'Instances[0].InstanceId' --output text)

VOL_NOTRIM=$(aws ec2 create-volume --availability-zone "$AZ_A" --volume-type gp3 --size 50 \
  --tag-specifications "$(tagspec volume vol-notrim)" --query VolumeId --output text)
# shellcheck disable=SC2086
VOL_TRIM=$(aws ec2 create-volume --availability-zone "$AZ_A" --volume-type gp3 --size 50 $TRIM_FLAGS \
  --tag-specifications "$(tagspec volume vol-trim)" --query VolumeId --output text)

aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
aws ec2 wait volume-available --volume-ids "$VOL_NOTRIM" "$VOL_TRIM"
aws ec2 attach-volume --volume-id "$VOL_NOTRIM" --instance-id "$INSTANCE_ID" --device /dev/sdf >/dev/null
aws ec2 attach-volume --volume-id "$VOL_TRIM"   --instance-id "$INSTANCE_ID" --device /dev/sdg >/dev/null

cat > "$STATE_DIR/trim.env" <<EOT
INSTANCE_ID=$INSTANCE_ID
VOL_NOTRIM=$VOL_NOTRIM
VOL_TRIM=$VOL_TRIM
EOT
echo "Listo. Estado en $STATE_DIR/trim.env"
echo "Copia 11-trim-on-instance.sh a la instancia y ejecútalo con:"
echo "  VOL_NOTRIM=$VOL_NOTRIM VOL_TRIM=$VOL_TRIM sudo -E bash 11-trim-on-instance.sh setup"
echo "Conexión: aws ssm start-session --target $INSTANCE_ID"
