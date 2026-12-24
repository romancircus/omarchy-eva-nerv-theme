#!/usr/bin/env bash
set -euo pipefail

# EVA-NERV v4.1 (IREUL) uninstaller for Omarchy
# Safely removes only symlinks pointing into this repository and disables plugins.

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="$HOME/.config/omarchy"
THEME_LINK="$CONFIG_DIR/themes/eva-nerv"
PLUGINS_DIR="$CONFIG_DIR/plugins"

if command -v omarchy >/dev/null 2>&1; then
  for plugin in ireul.eva-bar ireul.eva-deck; do
    omarchy plugin disable "$plugin" >/dev/null 2>&1 || true
  done
fi

for plugin in ireul.eva-bar ireul.eva-deck; do
  dst="$PLUGINS_DIR/$plugin"
  if [[ -L "$dst" ]]; then
    target="$(realpath -e -- "$dst" 2>/dev/null || true)"
    if [[ "$target" == "$ROOT/plugins/$plugin" ]]; then
      rm -f -- "$dst"
      printf 'Removed plugin link: %s\n' "$dst"
    fi
  fi
done

if [[ -L "$THEME_LINK" ]]; then
  target="$(realpath -e -- "$THEME_LINK" 2>/dev/null || true)"
  if [[ "$target" == "$ROOT" ]]; then
    rm -f -- "$THEME_LINK"
    printf 'Removed theme link: %s\n' "$THEME_LINK"
  fi
fi

if command -v omarchy-shell >/dev/null 2>&1; then
  omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
fi

printf '\nUninstalled EVA-NERV symlinks.\n'
printf 'If eva-nerv is still active, switch back with: omarchy theme set <your-theme>\n'
