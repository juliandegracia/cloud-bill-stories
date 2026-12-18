# Cloud Bill Stories

Scripts y consultas que acompañan a la serie [Cloud Bill Stories](https://dev.to/juliandegracia/cloud-bill-stories-0-tu-factura-de-aws-tiene-cosas-que-contarte-2i4d): casos reales de factura AWS, con cifras, código reproducible y la decisión del cliente.

| # | Post | Carpeta |
| --- | --- | --- |
| 1 | [El NAT Gateway que cobraba €850 al mes por no hacer nada](https://dev.to/juliandegracia/cloud-bill-stories-1-nat-gateway-que-cobraba-eu850-al-mes-por-no-hacer-nada-22m2) | [`01-nat-gateway/`](01-nat-gateway/) |
| 2 | [CloudWatch es la fuga silenciosa de tu factura AWS](https://dev.to/juliandegracia/cloud-bill-stories-2-cloudwatch-es-la-fuga-silenciosa-de-tu-factura-aws-4jmf) | [`02-cloudwatch/`](02-cloudwatch/) |
| 3 | [Lo que sobrevive al proyecto: snapshots, IPs y herramientas olvidadas](https://dev.to/juliandegracia/cloud-bill-stories-3-lo-que-sobrevive-al-proyecto-snapshots-ips-y-herramientas-olvidadas-3if1) | [`03-recursos-huerfanos/`](03-recursos-huerfanos/) |
| 4 | [El mes en que la factura bajó un 18,8% (y por qué no bastaba con eso)](https://dev.to/juliandegracia/cloud-bill-stories-4-el-mes-en-que-la-factura-bajo-un-188-y-por-que-no-bastaba-con-eso-32gg) | [`04-verificar-ahorro/`](04-verificar-ahorro/) |
| 5 | [Savings Plans que restan: cómo leer un compromiso en la factura](https://dev.to/juliandegracia/cloud-bill-stories-5-savings-plans-que-restan-como-leer-un-compromiso-en-la-factura-5588) | [`05-savings-plans/`](05-savings-plans/) |
| 6 | Tu no-prod cuesta más que tu producción *(próximamente)* | [`06-no-prod/`](06-no-prod/) |
| 7 | El ahorro que espera una firma *(próximamente)* | [`07-decisiones/`](07-decisiones/) |

## Categoría re:Invent 2026

Lectura FinOps de los anuncios de re:Invent 2026: disponibilidad, gobierno y coste, con laboratorio cuando aporta.

| Post | Carpeta |
| --- | --- |
| [TRIM llega a EBS: deja de pagar snapshots por bloques que ya borraste](https://dev.to/juliandegracia/trim-llega-a-ebs-deja-de-pagar-snapshots-por-bloques-que-ya-borraste-con-laboratorio-reinvent-3i14) | [`reinvent-2026/ebs-trim/`](reinvent-2026/ebs-trim/) (laboratorio) |
| [EBS Multi-AZ volumes: resiliencia de serie, coste a decidir](https://dev.to/juliandegracia/ebs-multi-az-volumes-resiliencia-de-serie-coste-a-decidir-reinvent-2026-4fae) | — |

Cada carpeta contiene lo necesario para reproducir el análisis del post en tu propia cuenta. Ejecuta los scripts con credenciales de solo lectura y revisa la salida antes de aplicar ningún cambio. Los precios que aparecen son referencias on-demand de eu-west-1; verifícalos en la [calculadora de AWS](https://calculator.aws/).

Las plantillas con las que trabajamos estos casos (madurez, tagging, auditoría y business case, compromisos, unit economics) están en el [FinOps Action Kit](https://go.hotmart.com/C107553118K?dp=1).

Licencia: [MIT](LICENSE).
