SELECT CommitmentDiscountName                         AS compromiso,
       CommitmentDiscountType                         AS tipo,
       round(sum(ListCost), 0)                        AS coste_on_demand,
       round(sum(EffectiveCost), 0)                   AS coste_efectivo,
       round(sum(ListCost) - sum(EffectiveCost), 0)   AS ahorro_neto
FROM   focus_data
WHERE  CommitmentDiscountId IS NOT NULL
  AND  BillingPeriodStart >= DATE '2026-10-01'
GROUP  BY 1, 2
ORDER  BY ahorro_neto DESC;
