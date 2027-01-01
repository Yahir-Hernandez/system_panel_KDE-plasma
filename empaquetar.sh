#!/usr/bin/env bash
# SPDX-License-Identifier: LGPL-2.0-or-later
# Crea el archivo .plasmoid para KDE Store, solo con lo que Plasma necesita.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
python3 - "${1:-.}" <<'PY'
import json, pathlib, sys, zipfile
version = json.load(open("metadata.json"))["KPlugin"]["Version"]
destino = pathlib.Path(sys.argv[1]) / f"system-panel-{version}.plasmoid"
archivos = ["metadata.json", "LICENSE", "README.md", *sorted(str(p) for p in pathlib.Path("contents").rglob("*") if p.is_file())]
with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as paquete:
    for archivo in archivos:
        paquete.write(archivo)
print(f"Listo: {destino} ({len(archivos)} archivos)")
PY
