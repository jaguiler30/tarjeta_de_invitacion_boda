"""
Genera un enlace personalizado para cada invitado.

Cómo usarlo:
  1. Escribe la lista en herramientas/invitados.csv  (nombre;cupos)
  2. Desde la carpeta del proyecto ejecuta:
         python herramientas/generar_invitados.py
  3. Se crea la carpeta  i/  con una página por invitado y el archivo
     herramientas/enlaces.txt con todos los enlaces listos para copiar.
  4. Sube los cambios a GitHub (git add -A, commit, push).

Cada página nueva tiene la vista previa de WhatsApp con el nombre del
invitado y lo lleva a la invitación con su nombre y sus cupos.
"""
import csv
import html
import os
import re
import shutil
import unicodedata
from urllib.parse import quote

# Dirección donde está publicada la tarjeta (sin "/" al final).
# Si algún día compran un dominio propio, cámbienlo aquí.
BASE = "https://jaguiler30.github.io/tarjeta_de_invitacion_boda"

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LISTA = os.path.join(RAIZ, "herramientas", "invitados.csv")
SALIDA = os.path.join(RAIZ, "i")
ENLACES = os.path.join(RAIZ, "herramientas", "enlaces.txt")

PLANTILLA = """<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{nombre} · Boda de Jhon &amp; Tatiana</title>
<meta property="og:title" content="{nombre}, ¡estás invitado a la boda de Jhon &amp; Tatiana!">
<meta property="og:description" content="13 de marzo de 2027 · Finca San Gabriel de las Palmas, Apiay - Villavicencio">
<meta property="og:image" content="{base}/img/ilustracion.jpg">
<meta property="og:type" content="website">
<meta property="og:url" content="{base}/i/{slug}/">
<meta http-equiv="refresh" content="0; url={destino}">
<script>location.replace("{destino}");</script>
</head>
<body style="background:#efe2cf;font-family:sans-serif;text-align:center;padding-top:40vh;color:#4e3324">
Abriendo tu invitación… <a href="{destino}">toca aquí</a> si no abre sola.
</body>
</html>
"""


def slug(texto):
    """'José Pérez y Esposa' -> 'jose-perez-y-esposa'"""
    t = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")


def main():
    if os.path.isdir(SALIDA):
        shutil.rmtree(SALIDA)          # se regenera completa cada vez
    os.makedirs(SALIDA)

    usados, lineas = set(), []
    with open(LISTA, encoding="utf-8-sig", newline="") as f:
        for fila in csv.DictReader(f, delimiter=";"):
            nombre = (fila.get("nombre") or "").strip()
            if not nombre:
                continue
            cupos = (fila.get("cupos") or "1").strip() or "1"
            s = base = slug(nombre)
            n = 2
            while s in usados:            # dos invitados con el mismo nombre
                s = f"{base}-{n}"; n += 1
            usados.add(s)

            destino = f"../../?invitado={quote(nombre)}&cupos={quote(cupos)}"
            os.makedirs(os.path.join(SALIDA, s))
            with open(os.path.join(SALIDA, s, "index.html"), "w", encoding="utf-8") as p:
                p.write(PLANTILLA.format(nombre=html.escape(nombre), base=BASE, slug=s, destino=destino))
            lineas.append(f"{nombre} ({cupos}): {BASE}/i/{s}/")

    with open(ENLACES, "w", encoding="utf-8") as f:
        f.write("\n".join(lineas) + "\n")
    print("\n".join(lineas))
    print(f"\nListo: {len(lineas)} invitados. Los enlaces quedaron en herramientas/enlaces.txt")


if __name__ == "__main__":
    main()
