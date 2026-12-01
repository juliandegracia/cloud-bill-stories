# 01 · NAT Gateway: cuánto, dónde y quién

Scripts del [post #1](https://dev.to/juliandegracia/cloud-bill-stories-1-nat-gateway-que-cobraba-eu850-al-mes-por-no-hacer-nada-22m2) de la serie Cloud Bill Stories. Tres pasos, de lo barato a lo preciso. Cada uno responde a una pregunta distinta.

| Paso | Pregunta | Fichero | Requisitos |
| --- | --- | --- | --- |
| 1 | ¿Cuánto cuesta el NAT en cada cuenta? | `01_cost_explorer_nat.sh` | AWS CLI con `ce:GetCostAndUsage` (ideal desde la cuenta de gestión) |
| 2 | ¿Qué NAT Gateway mueve los bytes? | `02_cloudwatch_nat_bytes.sh` | `ec2:DescribeNatGateways`, `cloudwatch:GetMetricStatistics`, `bc` |
| 3 | ¿A dónde va ese tráfico? | `03_athena_nat_destinations.sql` | VPC Flow Logs con formato extendido en S3 (Parquet) y una tabla Athena |

Regla rápida: si `NatGateway-Bytes` supera el 5% de la factura, o si en una cuenta la línea de bytes es más de tres veces la de horas, hay tráfico que no debería pasar por ahí.

## Flow Logs: formato necesario para el paso 3

El formato por defecto no incluye el destino real detrás del NAT ni el servicio de AWS. Crea el flow log sobre la ENI del NAT Gateway con un formato personalizado que incluya al menos:

```
${account-id} ${vpc-id} ${az-id} ${srcaddr} ${dstaddr} ${pkt-srcaddr} ${pkt-dstaddr} ${pkt-dst-aws-service} ${bytes} ${flow-direction} ${traffic-path} ${start} ${end} ${action}
```

`pkt-dst-aws-service` (campos de la versión 5) nombra el servicio de AWS de destino cuando la IP pertenece a un rango de AWS (S3, DYNAMODB, EC2, CLOUDFRONT…; muchos caen en el genérico AMAZON). `traffic-path = 2` identifica el tráfico que salió por un NAT Gateway. Envía los logs a S3 en Parquet con particiones compatibles con Hive para que Athena escanee poco.

## Quién lo creó y quién lo usa

- **Quién creó el NAT**: el evento `CreateNatGateway` en CloudTrail (`userIdentity`, `sourceIPAddress`), con 90 días de historial sin trail propio.
- **Quién genera el tráfico**: desde noviembre de 2026, [Networking Flexible Cost Allocation](https://docs.aws.amazon.com/vpc/latest/userguide/networking-flexible-cost-allocation.html) desglosa en el CUR el coste del NAT por subred, recurso o cuenta.

Gracias a los lectores que aportaron estas dos ideas y la variante por servicio de la consulta del paso 3.
