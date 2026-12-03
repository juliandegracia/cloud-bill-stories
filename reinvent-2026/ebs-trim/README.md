# Lab: ¿cuánto adelgaza un snapshot de EBS con TRIM? (re:Invent 2026)

Laboratorio del post [*"TRIM llega a EBS: deja de pagar snapshots por bloques que ya borraste"*](https://dev.to/juliandegracia/trim-llega-a-ebs-deja-de-pagar-snapshots-por-bloques-que-ya-borraste-con-laboratorio-reinvent-3i14) (serie Cloud Bill Stories, categoría re:Invent 2026).

## Hipótesis

Con TRIM activado en el volumen y `fstrim` en el sistema operativo, los bloques borrados dejan de copiarse en los snapshots posteriores. Sin TRIM, los bloques borrados siguen en el snapshot aunque ya no tengan datos útiles.

> ⚠️ TRIM en EBS se anunció el 30-nov-2026. El **nombre exacto del parámetro** para activarlo con la CLI no aparece en el anuncio: está como `TRIM_FLAGS` en `scripts/00-env.sh`. Rellénalo con la [documentación de EBS](https://docs.aws.amazon.com/ebs/latest/userguide/) y actualiza la AWS CLI a la última versión antes de empezar.

## Requisitos

- AWS CLI v2 actualizada y `jq`.
- Permisos sobre EC2, EBS y las EBS direct APIs (`ebs:ListSnapshotBlocks`, `ebs:ListChangedBlocks`).
- Una subred en una región donde TRIM para EBS esté disponible.
- Un instance profile con `AmazonSSMManagedInstanceCore` para entrar por Session Manager (sin claves SSH).
- Coste estimado: **unos pocos dólares** si ejecutas `99-cleanup.sh` al terminar.

## Estructura

```
scripts/
  00-env.sh               variables (región, AZ, subred, precio de snapshot, TRIM_FLAGS)
  10-trim-create.sh       instancia Nitro + 2 volúmenes gp3 de 50 GB (con y sin TRIM)
  11-trim-on-instance.sh  DENTRO de la instancia: formatea, escribe, borra, fstrim
  12-snapshot.sh          snapshot de ambos volúmenes con una etiqueta de paso
  13-trim-measure.sh      cuenta los bloques de cada snapshot (EBS direct APIs) → GB y $/mes
  99-cleanup.sh           borra todo lo etiquetado lab=ebs-reinvent2026
```

## Pasos

```bash
source scripts/00-env.sh
./scripts/10-trim-create.sh          # crea instancia y vol-notrim / vol-trim
# Conéctate: aws ssm start-session --target $INSTANCE_ID
# En la instancia: export VOL_NOTRIM=vol-... VOL_TRIM=vol-... (10-trim-create.sh te los imprime)

# Fase 1: formatear y montar (sin opción discard y con fstrim.timer parado: TRIM manual)
sudo -E bash 11-trim-on-instance.sh setup
# En tu equipo:
./scripts/12-snapshot.sh s0-vacio

# Fase 2: escribir 20 GB de datos aleatorios en cada volumen
sudo -E bash 11-trim-on-instance.sh write 20
./scripts/12-snapshot.sh s1-20GB

# Fase 3: borrar y lanzar fstrim
sudo -E bash 11-trim-on-instance.sh delete-trim
./scripts/12-snapshot.sh s2-borrado-trim

# Fase 4: escribir 5 GB nuevos
sudo -E bash 11-trim-on-instance.sh write 5
./scripts/12-snapshot.sh s3-5GB-nuevos

./scripts/13-trim-measure.sh         # tabla de resultados
```

## Cómo se mide

El tamaño que muestra la consola para un snapshot es el del volumen, no el de los datos. Por eso usamos las EBS direct APIs:

- `list-snapshot-blocks`: bloques que contiene cada snapshot (512 KiB). Bloques × tamaño = datos reales del snapshot.
- `list-changed-blocks`: bloques distintos entre dos snapshots consecutivos del mismo volumen, que es el incremento que se paga.

`13-trim-measure.sh` lo convierte a GB y a dólares al mes con `SNAP_PRICE_GB_MONTH`.

## Resultado esperado

| Snapshot | Sin TRIM | Con TRIM |
|---|---|---|
| s0-vacio | ~0 GB | ~0 GB |
| s1-20GB | ~20 GB | ~20 GB |
| s2-borrado-trim | ~20 GB | ~0 GB |
| s3-5GB-nuevos | 20–25 GB* | ~5 GB |

\* Sin TRIM, ext4 puede reutilizar bloques liberados para los 5 GB nuevos, así que el resultado puede quedar entre 20 y 25 GB. Es parte de lo que queremos observar.

## Qué anotar

- La salida de `fstrim -v` (bytes descartados según el SO) frente a la diferencia real entre s1 y s2.
- Los bloques cambiados entre s1 y s2 (`CAMBIO_GB`) en cada volumen.
- **Variante opcional**: monta con `-o discard` en lugar de usar `fstrim` y repite. Compara con `time rm -rf` lo que tarda un borrado grande con y sin `discard`.
- **Variante opcional**: repite el experimento con un Adaptive Volume (gp3a), donde TRIM viene activado por defecto y también reduce el coste del volumen.

## Limpieza

```bash
./scripts/99-cleanup.sh
```

Borra instancias, volúmenes y snapshots con la etiqueta `lab=ebs-reinvent2026`. Revisa la consola después: los snapshots son justo el tipo de recurso que sobrevive a los laboratorios.
