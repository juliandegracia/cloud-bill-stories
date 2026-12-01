#!/usr/bin/env bash
# Uso: ./mom_by_service.sh 2026-08-01 2026-09-01 2026-10-01
A=$1; B=$2; C=$3
q() { aws ce get-cost-and-usage --time-period Start=$1,End=$2 --granularity MONTHLY \
      --metrics UnblendedCost --group-by Type=DIMENSION,Key=SERVICE \
      --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' --output text; }
join -t $'\t' -a1 -a2 -e 0 -o 0,1.2,2.2 <(q $A $B | sort) <(q $B $C | sort) |
awk -F'\t' '{printf "%+10.0f %10.0f %10.0f  %s\n", $3-$2, $2, $3, $1}' |
sort -n | (echo "     DELTA       MES1       MES2  SERVICIO"; cat)
