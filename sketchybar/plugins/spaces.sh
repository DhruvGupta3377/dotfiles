#!/usr/bin/env bash

# Refreshes every workspace item (space.<workspace>, added in sketchybarrc) in one sketchybar call.
# The focused workspace gets the active background, a workspace showing on another display a fainter
# one, and every workspace a label with the icons of its apps. Written for macOS's bash 3.2.

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map.sh"

# Give AeroSpace a moment to settle monitor assignments after lid close/open or display changes.
if [ "$SENDER" = "display_change" ] || [ "$SENDER" = "system_woke" ]; then
  sleep 0.3
fi

# "<workspace>|<app>" per window, on any workspace of any display.
windows=$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)
existing_items=$(sketchybar --query bar 2>/dev/null | grep -oE '"space\.[^"]+"' | tr -d '"')

seen_items=""
args=()
while read -r workspace focused visible display; do
  [ -n "$workspace" ] || continue
  item="space.$workspace"
  seen_items+=$'\n'"$item"
  apps=$(printf '%s\n' "$windows" | grep "^$workspace|" | cut -d'|' -f2- | sort -u)

  item_exists=false
  if printf '%s\n' "$existing_items" | grep -Fxq "$item"; then
    item_exists=true
  fi

  # AeroSpace's default config has 35 workspaces, so draw only the ones in use or on screen.
  if [ -z "$apps" ] && [ "$visible" != true ]; then
    if [ "$item_exists" = true ]; then
      args+=(--set "$item" drawing=off)
    fi
    continue
  fi

  # Dynamically add workspaces AeroSpace creates on display changes (e.g. space.10, space.11).
  if [ "$item_exists" = false ]; then
    sketchybar --add item "$item" left \
      --move "$item" before chevron \
      --set "$item" \
      drawing=off \
      background.color=$TRANSPARENT \
      background.corner_radius=5 \
      background.height=26 \
      background.drawing=off \
      background.padding_left=6 \
      background.padding_right=6 \
      icon="$workspace" \
      icon.font="SF Mono:Bold:14.0" \
      icon.highlight_color=$SPACE_HIGHLIGHT_COLOR \
      label.drawing=off \
      label.font="sketchybar-app-font:Regular:12.5" \
      label.y_offset=0 \
      click_script="aerospace workspace $workspace"
  fi

  args+=(--set "$item" drawing=on display="$display")

  if [ "$focused" = true ]; then
    args+=(--set "$item" background.drawing=on background.color=$SPACE_ACTIVE_BG_COLOR
      icon.color=$SPACE_ACTIVE_COLOR label.color=$SPACE_ACTIVE_COLOR)
  elif [ "$visible" = true ]; then
    args+=(--set "$item" background.drawing=on background.color=$ITEM_BG_COLOR
      icon.color=$SPACE_ACTIVE_COLOR label.color=$SPACE_ACTIVE_COLOR)
  else
    args+=(--set "$item" background.drawing=off
      icon.color=$SPACE_INACTIVE_COLOR label.color=$SPACE_INACTIVE_COLOR)
  fi

  icons=""
  while IFS= read -r app; do
    [ -n "$app" ] || continue
    __icon_map "$app"
    [ "$icon_result" != ":default:" ] && icons+="$icon_result"
  done <<<"$apps"

  if [ -n "$icons" ]; then
    args+=(--set "$item" icon.padding_left=8 icon.padding_right=6 label="$icons" label.padding_right=10 label.drawing=on)
  else
    args+=(--set "$item" icon.padding_left=10 icon.padding_right=10 label.drawing=off)
  fi
done <<<"$(aerospace list-workspaces --all \
  --format '%{workspace} %{workspace-is-focused} %{workspace-is-visible} %{monitor-appkit-nsscreen-screens-id}' 2>/dev/null)"

# Hide any previously created space.* items that AeroSpace no longer reports.
while IFS= read -r existing; do
  [ -n "$existing" ] || continue
  if ! printf '%s\n' "$seen_items" | grep -Fxq "$existing"; then
    args+=(--set "$existing" drawing=off)
  fi
done <<<"$existing_items"

[ ${#args[@]} -gt 0 ] && sketchybar "${args[@]}"
