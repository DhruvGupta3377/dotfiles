#!/bin/bash

STATE_FILE="/tmp/sketchybar_timer_state"
SKETCHYBAR="/opt/homebrew/bin/sketchybar"

source "$CONFIG_DIR/colors.sh"

format_time() {
  local total="$1"
  if [ "$total" -lt 0 ]; then
    total=0
  fi
  local h=$((total / 3600))
  local m=$(((total % 3600) / 60))
  local s=$((total % 60))
  if [ "$h" -gt 0 ]; then
    printf "%d:%02d:%02d" "$h" "$m" "$s"
  else
    printf "%02d:%02d" "$m" "$s"
  fi
}

hide_timer() {
  rm -f "$STATE_FILE"
  "$SKETCHYBAR" --set "${NAME:-timer}" drawing=off update_freq=0
}

if [ ! -f "$STATE_FILE" ]; then
  hide_timer
  exit 0
fi

STATE=""
END_EPOCH=0
REMAINING=0
DONE_UNTIL=0
LABEL=""

while IFS='=' read -r key val; do
  case "$key" in
    STATE) STATE="$val" ;;
    END_EPOCH) END_EPOCH="$val" ;;
    REMAINING) REMAINING="$val" ;;
    DONE_UNTIL) DONE_UNTIL="$val" ;;
    LABEL) LABEL="$val" ;;
  esac
done < "$STATE_FILE"

NOW=$(date +%s)

case "$STATE" in
  running)
    REM=$((END_EPOCH - NOW))
    if [ "$REM" -le 0 ]; then
      DONE_UNTIL=$((NOW + 8))
      {
        printf "STATE=done\n"
        printf "DONE_UNTIL=%s\n" "$DONE_UNTIL"
        printf "LABEL=%s\n" "$LABEL"
      } > "$STATE_FILE"

      (afplay /System/Library/Sounds/Glass.aiff >/dev/null 2>&1 &)
      if [ -n "$LABEL" ]; then
        (osascript -e "display notification \"${LABEL//\"/\\\"}\" with title \"Timer Done\"" >/dev/null 2>&1 &)
      else
        (osascript -e 'display notification "Time is up!" with title "Timer Done"' >/dev/null 2>&1 &)
      fi

      TEXT="00:00"
      [ -n "$LABEL" ] && TEXT="00:00 · $LABEL"
      "$SKETCHYBAR" --set "${NAME:-timer}" \
        drawing=on \
        update_freq=1 \
        icon="󱎫" \
        icon.color="$RED" \
        label="$TEXT" \
        label.color="$RED"
      exit 0
    fi

    COLOR="$BLUE"
    LABEL_COLOR="$TEXT_PRIMARY"
    if [ "$REM" -le 10 ]; then
      COLOR="$RED"
      LABEL_COLOR="$RED"
    elif [ "$REM" -le 60 ]; then
      COLOR="$YELLOW"
      LABEL_COLOR="$YELLOW"
    fi

    TIME_STR=$(format_time "$REM")
    [ -n "$LABEL" ] && TIME_STR="$TIME_STR · $LABEL"

    "$SKETCHYBAR" --set "${NAME:-timer}" \
      drawing=on \
      update_freq=1 \
      icon="󰔛" \
      icon.color="$COLOR" \
      label="$TIME_STR" \
      label.color="$LABEL_COLOR"
    ;;
  paused)
    TIME_STR=$(format_time "$REMAINING")
    [ -n "$LABEL" ] && TIME_STR="$TIME_STR · $LABEL"
    "$SKETCHYBAR" --set "${NAME:-timer}" \
      drawing=on \
      update_freq=0 \
      icon="󰏤" \
      icon.color="$YELLOW" \
      label="$TIME_STR" \
      label.color="$TEXT_MUTED"
    ;;
  done)
    if [ "$NOW" -ge "$DONE_UNTIL" ]; then
      hide_timer
    else
      TEXT="00:00"
      [ -n "$LABEL" ] && TEXT="00:00 · $LABEL"
      "$SKETCHYBAR" --set "${NAME:-timer}" \
        drawing=on \
        update_freq=1 \
        icon="󱎫" \
        icon.color="$RED" \
        label="$TEXT" \
        label.color="$RED"
    fi
    ;;
  *)
    hide_timer
    ;;
esac
