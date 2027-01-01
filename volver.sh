#!/usr/bin/env bash
# SPDX-License-Identifier: LGPL-2.0-or-later
# Regresa a la versión que tenías antes de la última instalación.
reiniciar_plasma() {
  echo "Reinicio Plasma; el panel desaparece unos segundos."
  if systemctl --user is-active --quiet plasma-plasmashell.service 2>/dev/null; then
    systemctl --user restart plasma-plasmashell.service
  elif pgrep -u "$(id -u)" -x plasmashell >/dev/null; then
    kquitapp6 plasmashell >/dev/null 2>&1 || true
    sleep 1
    kstart plasmashell >/dev/null 2>&1 &
  fi
}
if [ "${1:-}" = --solo-funciones ]; then return 0; fi
set -euo pipefail
destino="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids/com.github.yahir.systempanel"
estado="${XDG_STATE_HOME:-$HOME/.local/state}/system-panel"
copia="$(ls -1 "$estado"/respaldo-*.tar.gz 2>/dev/null | tail -1 || true)"
if [ -z "$copia" ]; then echo "No hay ninguna copia en $estado. No cambié nada."; exit 1; fi
# Lo que hay ahora también se guarda, y .git no se toca.
tar czf "$estado/antes-de-volver-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$destino" .
rm -rf "$destino/contents"
tar xzf "$copia" -C "$destino" --exclude=./.git
reiniciar_plasma
echo "Listo. Se restauró $copia"
