#!/usr/bin/env bash
# SPDX-License-Identifier: LGPL-2.0-or-later
# Instala System Panel para tu usuario. No usa sudo.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Ejecútalo con tu usuario, sin sudo. No cambié nada."; exit 1; fi
aqui="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
id=com.github.yahir.systempanel
destino="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids/$id"
estado="${XDG_STATE_HOME:-$HOME/.local/state}/system-panel"
if [ "$aqui" -ef "$destino" ]; then echo "Este script ya está en la carpeta instalada; ejecútalo desde el paquete descargado."; exit 1; fi

# Copia completa de lo que había, incluidos .git y los cambios sin guardar
if [ -e "$destino/metadata.json" ]; then
  mkdir -p "$estado"
  copia="$estado/respaldo-$(date +%Y%m%d-%H%M%S).tar.gz"
  tar czf "$copia" -C "$destino" .
  echo "Copia de la versión anterior: $copia"
fi

# Se reemplaza solo el código: .git y cualquier otro archivo tuyo se quedan.
mkdir -p "$destino"
rm -rf "$destino/contents"
# -f: reemplaza también los archivos que quedaron como solo lectura.
for f in metadata.json contents po prototipo LICENSE README.md instalar.sh volver.sh; do cp -Rf "$aqui/$f" "$destino/"; done
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/plasmashell/qmlcache"

# Desde la 2.3 Plasma guarda la configuración del panel en otro grupo. Se copia
# la que tenías; la original se queda para que volver.sh también la encuentre.
config="${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc"
if [ -f "$config" ]; then
  nuevo="$(awk -v id="$id" '
    /^\[/ { grupo = $0; existe[grupo] = 1 }
    $0 == "plugin=" id { mio[grupo] = 1 }
    { linea[NR] = $0; de[NR] = grupo }
    END {
      for (i = 1; i <= NR; i++) {
        g = de[i]; p = index(g, "[Configuration][")
        if (!p) continue
        base = substr(g, 1, p - 1)
        if (!(base in mio) || (base "[General]") in existe) continue
        print linea[i] == g ? base substr(g, p + 15) : linea[i]
      }
    }' "$config")"
  if [ -n "$nuevo" ]; then
    mkdir -p "$estado"
    cp "$config" "$estado/appletsrc-$(date +%Y%m%d-%H%M%S)"
    printf '\n%s\n' "$nuevo" >> "$config"
    echo "Conservé tu configuración de System Panel."
  fi
fi

. "$aqui/volver.sh" --solo-funciones
reiniciar_plasma
echo "Listo. Si aún no lo tienes en el panel: clic derecho en el panel, Añadir elementos gráficos, System Panel."
