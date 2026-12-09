# 03 · Recursos que sobreviven al proyecto

Scripts del [post #3](https://dev.to/juliandegracia/cloud-bill-stories-3-lo-que-sobrevive-al-proyecto-snapshots-ips-y-herramientas-olvidadas-3if1) de la serie Cloud Bill Stories. Ejecútalos con credenciales de solo lectura y revisa la salida antes de aplicar cambios. Precios de referencia eu-west-1; verifícalos en la [calculadora de AWS](https://calculator.aws/).

| Fichero | Qué lista |
| --- | --- |
| `01_snapshots_huerfanos.sh` | Snapshots cuyo volumen ya no existe y que no usa ninguna AMI propia, activa o deshabilitada |
| `02_eips_sin_asociar.sh` | IPs elásticas sin asociar |
| `03_dynamodb_sin_actividad.sh` | Tablas de DynamoDB sin lecturas en 30 días |
| `04_snapshots_amis_desregistradas.sh` | Snapshots que quedaron al desregistrar una AMI |

Notas sobre los snapshots:

- `describe-images` no devuelve por defecto las AMIs deshabilitadas. Los dos scripts de snapshots usan `--include-disabled` para no marcar como huérfanos los snapshots de esas AMIs (AWS no deja borrar el snapshot raíz de una AMI registrada, aunque esté deshabilitada).
- Al desregistrar una AMI, sus snapshots no se borran. El script 04 los encuentra por su descripción, `Created by CreateImage(...) for ami-...`. Revisa la Papelera de reciclaje antes de borrarlos: una AMI que está en ella no aparece en `describe-images`.

Gracias a los lectores del post que señalaron estos dos casos.
