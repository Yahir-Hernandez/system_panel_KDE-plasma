#!/usr/bin/env bash
# SPDX-License-Identifier: LGPL-2.0-or-later
# Goes back to the version you had before the last installation.
restart_plasma() {
  echo "Restarting Plasma; the panel disappears for a few seconds."
  if systemctl --user is-active --quiet plasma-plasmashell.service 2>/dev/null; then
    systemctl --user restart plasma-plasmashell.service
  elif pgrep -u "$(id -u)" -x plasmashell >/dev/null; then
    kquitapp6 plasmashell >/dev/null 2>&1 || true
    sleep 1
    kstart plasmashell >/dev/null 2>&1 &
  fi
}
if [ "${1:-}" = --functions-only ]; then return 0; fi
set -euo pipefail
target="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids/com.github.yahir.systempanel"
state="${XDG_STATE_HOME:-$HOME/.local/state}/system-panel"
# The newest backup by the date in its name; up to 2.8.1 they were called "respaldo-".
name="$(ls -1 "$state" 2>/dev/null | grep -E '^(backup|respaldo)-[0-9-]+\.tar\.gz$' | sort -t- -k2 | tail -1 || true)"
if [ -z "$name" ]; then echo "There is no backup in $state. Nothing was changed."; exit 1; fi
backup="$state/$name"
# What is there now is saved too, and .git is left alone.
tar czf "$state/before-rollback-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$target" .
rm -rf "$target/contents"
tar xzf "$backup" -C "$target" --exclude=./.git
restart_plasma
echo "Done. Restored $backup"
