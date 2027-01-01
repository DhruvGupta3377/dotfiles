#!/bin/sh

source "$CONFIG_DIR/colors.sh"

label="$(date '+%a %d %b · %I:%M %p')"
sketchybar --set "$NAME" label="$label" label.color="$CLOCK_COLOR"
