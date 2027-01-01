#!/bin/sh

# front_app shows the focused app's name ($INFO of front_app_switched).
if [ "$SENDER" = "front_app_switched" ]; then
  app="$INFO"
else
  app="$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)"
fi

sketchybar --set "$NAME" label="$app"
