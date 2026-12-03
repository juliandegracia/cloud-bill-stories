#!/usr/bin/env bash
# Cuenta los bloques de cada snapshot con las EBS direct APIs y los convierte a GB y $/mes
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
CSV="$STATE_DIR/snaps.csv"

count_blocks() {  # $1 = snapshot-id → nº de bloques y tamaño de bloque
  local token="" total=0 bs=524288 out
  while :; do
    if [ -n "$token" ]; then out=$(aws ebs list-snapshot-blocks --snapshot-id "$1" --max-results 10000 --next-token "$token")
    else out=$(aws ebs list-snapshot-blocks --snapshot-id "$1" --max-results 10000); fi
    total=$(( total + $(jq '.Blocks | length' <<<"$out") ))
    bs=$(jq -r '.BlockSize // 524288' <<<"$out")
    token=$(jq -r '.NextToken // empty' <<<"$out")
    [ -z "$token" ] && break
  done
  echo "$total $bs"
}

count_changed() {  # $1 primero, $2 segundo → nº de bloques cambiados
  local token="" total=0 out
  while :; do
    if [ -n "$token" ]; then out=$(aws ebs list-changed-blocks --first-snapshot-id "$1" --second-snapshot-id "$2" --max-results 10000 --next-token "$token")
    else out=$(aws ebs list-changed-blocks --first-snapshot-id "$1" --second-snapshot-id "$2" --max-results 10000); fi
    total=$(( total + $(jq '.ChangedBlocks | length' <<<"$out") ))
    token=$(jq -r '.NextToken // empty' <<<"$out")
    [ -z "$token" ] && break
  done
  echo "$total"
}

printf "%-18s %-7s %-24s %10s %12s %12s\n" PASO ROL SNAPSHOT GB_TOTAL CAMBIO_GB USD_MES_FULL
declare -A prev
while IFS=, read -r step role snap; do
  read -r blocks bs < <(count_blocks "$snap")
  gb=$(awk -v b="$blocks" -v s="$bs" 'BEGIN{printf "%.2f", b*s/1024/1024/1024}')
  delta="-"
  if [ -n "${prev[$role]:-}" ]; then
    ch=$(count_changed "${prev[$role]}" "$snap")
    delta=$(awk -v b="$ch" -v s="$bs" 'BEGIN{printf "%.2f", b*s/1024/1024/1024}')
  fi
  usd=$(awk -v g="$gb" -v p="$SNAP_PRICE_GB_MONTH" 'BEGIN{printf "%.2f", g*p}')
  printf "%-18s %-7s %-24s %10s %12s %12s\n" "$step" "$role" "$snap" "$gb" "$delta" "$usd"
  prev[$role]="$snap"
done < "$CSV"
echo
echo "GB_TOTAL: datos referenciados por el snapshot. CAMBIO_GB: bloques distintos respecto al snapshot anterior del mismo volumen."
echo "USD_MES_FULL es una cota: EBS factura snapshots incrementales, así que el coste real de una cadena es menor que la suma."
