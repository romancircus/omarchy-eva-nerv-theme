#!/usr/bin/env bash
set -euo pipefail

# EVA-NERV v4.1 (IREUL) installer for Omarchy
# Symlinks the theme (and optionally the two theme-gated Quickshell plugins)
# so Omarchy treats this as your own local copy and preserves hyprland.lua
# and alacritty.toml instead of stripping executable configs from a git clone.

THEME_ONLY=0
APPLY_THEME=0

for arg in "$@"; do
  case "$arg" in
    --theme-only) THEME_ONLY=1 ;;
    --apply) APPLY_THEME=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [--theme-only] [--apply]

Options:
  --theme-only   Install only the theme files (skip Quickshell HUD plugins)
  --apply        Switch to eva-nerv immediately after linking
  -h, --help     Show this help message
EOF
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$arg" >&2
      exit 1
      ;;
  esac
done

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="$HOME/.config/omarchy"
THEMES_DIR="$CONFIG_DIR/themes"
PLUGINS_DIR="$CONFIG_DIR/plugins"
STAMP="$(date +%Y%m%d%H%M%S)"

link_item() {
  local src="$1"
  local dst="$2"
  local label="$3"

  if [[ -L "$dst" ]]; then
    if [[ "$(realpath -e -- "$dst" 2>/dev/null || true)" != "$src" ]]; then
      ln -sfn -- "$src" "$dst"
      printf 'Updated symlink for %s -> %s\n' "$label" "$src"
    else
      printf 'Already linked: %s\n' "$label"
    fi
  elif [[ -e "$dst" ]]; then
    local backup="${dst}.backup-${STAMP}"
    mv -- "$dst" "$backup"
    ln -s -- "$src" "$dst"
    printf 'Backed up existing %s to %s and linked new copy.\n' "$label" "$backup"
  else
    ln -s -- "$src" "$dst"
    printf 'Linked %s -> %s\n' "$label" "$src"
  fi
}

mkdir -p -- "$THEMES_DIR"
link_item "$ROOT" "$THEMES_DIR/eva-nerv" "theme eva-nerv"

if (( ! THEME_ONLY )); then
  mkdir -p -- "$PLUGINS_DIR"
  for plugin in ireul.eva-deck ireul.eva-bar; do
    link_item "$ROOT/plugins/$plugin" "$PLUGINS_DIR/$plugin" "plugin $plugin"
  done

  if command -v omarchy >/dev/null 2>&1; then
    for plugin in ireul.eva-deck ireul.eva-bar; do
      omarchy plugin validate "$PLUGINS_DIR/$plugin"
    done
    if command -v omarchy-shell >/dev/null 2>&1; then
      omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
    fi
    omarchy plugin enable ireul.eva-deck >/dev/null 2>&1 || true
    omarchy plugin enable ireul.eva-bar --section centerBegin >/dev/null 2>&1 || true
    printf 'Enabled theme-gated Quickshell plugins: ireul.eva-deck, ireul.eva-bar\n'
  else
    printf 'Note: omarchy CLI not found on PATH; skipped plugin validation/enable.\n'
  fi
fi

if (( APPLY_THEME )); then
  if command -v omarchy >/dev/null 2>&1; then
    omarchy theme set eva-nerv
  else
    printf 'Note: omarchy CLI not found on PATH; run "omarchy theme set eva-nerv" manually.\n'
  fi
else
  printf '\nInstalled. Activate with:\n  omarchy theme set eva-nerv\n'
fi

printf '\nRecommended fonts (Arch):\n  sudo pacman -S ttf-liberation noto-fonts-cjk\n'
