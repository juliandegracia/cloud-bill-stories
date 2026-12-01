#!/usr/bin/env bash
# Uso: ./ratio_entornos.sh 2026-10-01 2026-11-01
S=$1; E=$2
aws organizations list-accounts --query 'Accounts[].[Id,Name]' --output text > /tmp/cuentas.tsv
aws ce get-cost-and-usage --time-period Start=$S,End=$E --granularity MONTHLY \
  --metrics UnblendedCost --group-by Type=DIMENSION,Key=LINKED_ACCOUNT \
  --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' --output text > /tmp/coste.tsv
join -t $'\t' <(sort /tmp/cuentas.tsv) <(sort /tmp/coste.tsv) | awk -F'\t' '
  { env="otros"
    if ($2 ~ /-(pro|prod)$/) env="pro"; else if ($2 ~ /-(pre|stg)$/) env="pre";
    else if ($2 ~ /-dev$/) env="dev"; else if ($2 ~ /-inno$/) env="inno";
    t[env]+=$3 }
  END { for (e in t) printf "%-6s %10.0f\n", e, t[e];
        np=t["dev"]+t["pre"]+t["inno"];
        if (t["pro"]>0) printf "Ratio no-prod / prod: %.2f\n", np/t["pro"] }'
