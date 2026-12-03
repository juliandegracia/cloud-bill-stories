#!/usr/bin/env bash
# Variables del laboratorio. Uso: source scripts/00-env.sh
export AWS_REGION="${AWS_REGION:-eu-west-1}"
export AZ_A="${AZ_A:-eu-west-1a}"
export SUBNET_A="${SUBNET_A:-subnet-xxxxxxxx}"
export INSTANCE_PROFILE="${INSTANCE_PROFILE:-lab-ssm-profile}"   # con AmazonSSMManagedInstanceCore
export INSTANCE_TYPE="${INSTANCE_TYPE:-t3.medium}"               # Nitro
export SNAP_PRICE_GB_MONTH="${SNAP_PRICE_GB_MONTH:-0.05}"        # precio snapshot estándar de tu región

# --- Rellenar con la documentación de EBS (no aparece en el anuncio) ---
# Parámetro(s) de create-volume para ACTIVAR TRIM en el volumen:
export TRIM_FLAGS="${TRIM_FLAGS:-}"

export LAB_TAG="lab=ebs-reinvent2026"
export TAGS_SPEC_KEY="lab" TAGS_SPEC_VAL="ebs-reinvent2026"
export STATE_DIR="${STATE_DIR:-$(pwd)/.lab-state}"
mkdir -p "$STATE_DIR"

require() { for v in "$@"; do [ -n "${!v}" ] || { echo "Falta definir $v en 00-env.sh" >&2; exit 1; }; done; }
tagspec() { echo "ResourceType=$1,Tags=[{Key=lab,Value=ebs-reinvent2026},{Key=Name,Value=$2}]"; }
