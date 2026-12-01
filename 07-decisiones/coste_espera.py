#!/usr/bin/env python3
"""Coste de la espera: cuánto ahorro se ha perdido por propuestas sin decidir.
Uso: python3 coste_espera.py backlog.csv
CSV con columnas: propuesta, ahorro_mensual_eur, estado, fecha_presentacion (YYYY-MM-DD)
"""
import csv, sys
from datetime import date

ESPERANDO = {"esperando cliente", "reprogramada", "pendiente"}
hoy = date.today()
filas = []
with open(sys.argv[1], newline="", encoding="utf-8") as f:
    for r in csv.DictReader(f):
        if r["estado"].strip().lower() not in ESPERANDO:
            continue
        y, m, d = map(int, r["fecha_presentacion"].split("-"))
        meses = (hoy - date(y, m, d)).days / 30.4
        ahorro = float(r["ahorro_mensual_eur"])
        filas.append((ahorro * meses, ahorro, meses, r["propuesta"]))

total_mes = sum(f[1] for f in filas)
total_perdido = sum(f[0] for f in filas)
print(f"{'Perdido':>10} {'€/mes':>8} {'Meses':>6}  Propuesta")
for perdido, ahorro, meses, nombre in sorted(filas, reverse=True):
    print(f"{perdido:>10,.0f} {ahorro:>8,.0f} {meses:>6.1f}  {nombre}")
print(f"\nEn espera: {total_mes:,.0f} €/mes · Perdido hasta hoy: {total_perdido:,.0f} €")
