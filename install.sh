#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="copy"

if [ "${1:-}" = "--symlink" ]; then
  MODE="symlink"
fi

echo "Installing dotfiles from $REPO_DIR (mode: $MODE)..."

mkdir -p "$HOME/.config/sketchybar/plugins" "$HOME/.config/sketchybar/bin" "$HOME/.local/bin" "$HOME/Library/LaunchAgents"

if [ "$MODE" = "symlink" ]; then
  ln -sfn "$REPO_DIR/aerospace/.aerospace.toml" "$HOME/.aerospace.toml"
  ln -sfn "$REPO_DIR/sketchybar/sketchybarrc" "$HOME/.config/sketchybar/sketchybarrc"
  ln -sfn "$REPO_DIR/sketchybar/colors.sh" "$HOME/.config/sketchybar/colors.sh"
  ln -sfn "$REPO_DIR/sketchybar/bin/fn_timer_hotkey.swift" "$HOME/.config/sketchybar/bin/fn_timer_hotkey.swift"
  for plugin in "$REPO_DIR"/sketchybar/plugins/*.sh; do
    ln -sfn "$plugin" "$HOME/.config/sketchybar/plugins/$(basename "$plugin")"
  done
  ln -sfn "$REPO_DIR/local/bin/timer" "$HOME/.local/bin/timer"
else
  cp "$REPO_DIR/aerospace/.aerospace.toml" "$HOME/.aerospace.toml"
  cp "$REPO_DIR/sketchybar/sketchybarrc" "$HOME/.config/sketchybar/sketchybarrc"
  cp "$REPO_DIR/sketchybar/colors.sh" "$HOME/.config/sketchybar/colors.sh"
  cp "$REPO_DIR/sketchybar/bin/fn_timer_hotkey.swift" "$HOME/.config/sketchybar/bin/fn_timer_hotkey.swift"
  cp "$REPO_DIR"/sketchybar/plugins/*.sh "$HOME/.config/sketchybar/plugins/"
  cp "$REPO_DIR/local/bin/timer" "$HOME/.local/bin/timer"
fi

chmod +x "$HOME/.config/sketchybar/sketchybarrc" "$HOME/.config/sketchybar/plugins/"*.sh "$HOME/.local/bin/timer"

if command -v swiftc >/dev/null 2>&1; then
  echo "Building Fn+T timer hotkey helper..."
  swiftc -O "$HOME/.config/sketchybar/bin/fn_timer_hotkey.swift" -o "$HOME/.config/sketchybar/bin/fn-timer-hotkey"

  PLIST_DEST="$HOME/Library/LaunchAgents/com.sketchybar.timer-hotkey.plist"
  sed "s|__HOME__|$HOME|g" "$REPO_DIR/launchagents/com.sketchybar.timer-hotkey.plist.template" > "$PLIST_DEST"

  launchctl bootout "gui/$(id -u)" "$PLIST_DEST" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$PLIST_DEST"
  echo "Loaded LaunchAgent: $PLIST_DEST"
  echo "Note: Grant Accessibility permission to ~/.config/sketchybar/bin/fn-timer-hotkey if prompted."
else
  echo "Skipping fn-timer-hotkey build (swiftc not found)."
fi

echo "Done! Reload SketchyBar (sketchybar --reload) and AeroSpace (aerospace reload-config) to apply."
