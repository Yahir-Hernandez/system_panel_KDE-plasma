#!/usr/bin/env bash
# SPDX-License-Identifier: LGPL-2.0-or-later
# Installs System Panel for your user. Does not use sudo.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Run this as your own user, without sudo. Nothing was changed."; exit 1; fi
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
id=com.github.yahir.systempanel
target="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids/$id"
state="${XDG_STATE_HOME:-$HOME/.local/state}/system-panel"
if [ "$here" -ef "$target" ]; then echo "This script is already in the installed folder; run it from the downloaded package."; exit 1; fi

# Full copy of what was there, including .git and unsaved changes
if [ -e "$target/metadata.json" ]; then
  mkdir -p "$state"
  backup="$state/backup-$(date +%Y%m%d-%H%M%S).tar.gz"
  tar czf "$backup" -C "$target" .
  echo "Backup of the previous version: $backup"
fi

# Only the code is replaced: .git and any other file of yours stay.
mkdir -p "$target"
rm -rf "$target/contents"
# Scripts of earlier versions, which had Spanish names
rm -f "$target/instalar.sh" "$target/volver.sh" "$target/po/actualizar.sh"
# -f: also replaces files that were left read-only.
for f in metadata.json contents po LICENSE README.md install.sh rollback.sh; do cp -Rf "$here/$f" "$target/"; done
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/plasmashell/qmlcache"

# Since 2.3, Plasma stores the panel settings in another group. Your existing
# ones are copied; the originals stay so that rollback.sh can find them too.
config="${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc"
if [ -f "$config" ]; then
  new="$(awk -v id="$id" '
    /^\[/ { group = $0; exists[group] = 1 }
    $0 == "plugin=" id { mine[group] = 1 }
    { line[NR] = $0; from[NR] = group }
    END {
      for (i = 1; i <= NR; i++) {
        g = from[i]; p = index(g, "[Configuration][")
        if (!p) continue
        base = substr(g, 1, p - 1)
        if (!(base in mine) || (base "[General]") in exists) continue
        print line[i] == g ? base substr(g, p + 15) : line[i]
      }
    }' "$config")"
  if [ -n "$new" ]; then
    mkdir -p "$state"
    cp "$config" "$state/appletsrc-$(date +%Y%m%d-%H%M%S)"
    printf '\n%s\n' "$new" >> "$config"
    echo "Your System Panel settings were kept."
  fi
fi

. "$here/rollback.sh" --functions-only
restart_plasma
echo "Done. If it is not in your panel yet: right-click the panel, Add or Manage Widgets, System Panel."
