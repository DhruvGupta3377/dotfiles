#!/bin/sh

source "$CONFIG_DIR/colors.sh"

INFO="$(system_profiler SPBluetoothDataType -json 2>/dev/null)"
STATE="$(printf '%s' "$INFO" | jq -r '.SPBluetoothDataType[0].controller_properties.controller_state // empty')"
CONNECTED="$(printf '%s' "$INFO" | jq -r '[.SPBluetoothDataType[0].device_connected[]? | keys[]] | join(", ")')"

if [ "$STATE" != "attrib_on" ]; then
  ICON="󰋡"
  COLOR=$TEXT_MUTED
  LABEL=""
  DRAW_LABEL=off
elif [ -n "$CONNECTED" ]; then
  ICON="󰂯"
  COLOR=$DEFAULT_ICON_COLOR
  LABEL="$CONNECTED"
  DRAW_LABEL=on
else
  ICON="󰂯"
  COLOR=$TEXT_MUTED
  LABEL=""
  DRAW_LABEL=off
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$LABEL" label.drawing="$DRAW_LABEL"
