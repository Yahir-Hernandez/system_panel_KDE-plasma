#!/usr/bin/env bash
# SPDX-License-Identifier: LGPL-2.0-or-later
# Regenerates the translations: extracts the strings from the QML and compiles each .po file.
set -euo pipefail
cd "$(dirname "$0")/.."
d=plasma_applet_com.github.yahir.systempanel
find contents -name '*.qml' | sort | xgettext --files-from=- --from-code=UTF-8 -L JavaScript -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 --package-name="System Panel" -o po/$d.pot
for po in po/*.po; do
  l="$(basename "$po" .po)"
  msgmerge -q --update --backup=none "$po" po/$d.pot
  mkdir -p "contents/locale/$l/LC_MESSAGES"
  msgfmt --check-header --statistics "$po" -o "contents/locale/$l/LC_MESSAGES/$d.mo"
done
