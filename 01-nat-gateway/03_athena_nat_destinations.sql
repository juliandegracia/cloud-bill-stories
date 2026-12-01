-- Paso 3: a dónde va el tráfico que sale por NAT Gateway, últimos 30 días.
-- Requiere flow logs con formato personalizado (ver README).
-- Ajusta el nombre de la tabla y el precio por GB a tu región.

-- 3a. Por servicio de AWS de destino y origen: qué capa habla con qué servicio.
--     Lo que sale como AMAZON genérico o NULL (IP pública ajena) es lo que de verdad
--     necesita el NAT; el resto es candidato a endpoint o a otra ruta.
SELECT coalesce(pkt_dst_aws_service, 'EXTERNO')      AS servicio_destino,
       srcaddr                                        AS origen,
       round(sum(bytes) / 1e9, 1)                     AS gb,
       round(sum(bytes) / 1e9 * 0.048, 2)             AS coste_nat_usd
FROM   vpc_flow_logs
WHERE  traffic_path = 2            -- 2 = salió por un NAT Gateway
  AND  flow_direction = 'egress'
  AND  day >= date_format(current_date - interval '30' day, '%Y/%m/%d')
GROUP  BY 1, 2
ORDER  BY gb DESC
LIMIT  50;

-- 3b. Por IP de destino (versión del post), útil para el tráfico EXTERNO.
SELECT pkt_dstaddr                                    AS destino,
       round(sum(bytes) / 1e9, 1)                     AS gb,
       round(sum(bytes) / 1e9 * 0.048, 2)             AS coste_nat_usd
FROM   vpc_flow_logs
WHERE  traffic_path = 2
  AND  flow_direction = 'egress'
  AND  day >= date_format(current_date - interval '30' day, '%Y/%m/%d')
GROUP  BY pkt_dstaddr
ORDER  BY gb DESC
LIMIT  25;
