#!/usr/bin/env bash

STATE_DIR=${CHIP_STATE_DIR:-${TMPDIR:-/tmp}/sketchybar_chip}
DURATION=${CHIP_DURATION:-1.5}
SHOWN=10
HIDDEN=-60

mkdir -p "$STATE_DIR"

margin() {
  local screen width
  screen=$(sketchybar --query displays | jq '.[] | select(."arrangement-id" == 1) | .frame.w | floor')
  width=$({
    aerospace list-windows --all --format '%{workspace}|%{app-name}' | sort -u
    aerospace list-workspaces --focused
  } | awk -F'|' 'NF { n[$1] += (NF > 1) } END { w = 24; for (s in n) { c = n[s]; if (c > 2) c = 2; w += 32 + 18 * c } print w }')
  echo $(((screen - width) / 2))
}

show() {
  sketchybar --bar margin="$(margin)" --animate sin 12 --bar y_offset="$SHOWN"
}

hide() {
  sketchybar --animate sin 12 --bar y_offset="$HIDDEN"
}

case "${1:-${SENDER:-}}" in
toggle)
  if [ -f "$STATE_DIR/pinned" ]; then
    rm -f "$STATE_DIR/pinned"
    hide
  else
    touch "$STATE_DIR/pinned"
    show
  fi
  ;;
aerospace_workspace_change | show)
  [ "${1:-}" = show ] || [ -n "${FOCUSED_WORKSPACE:-}" ] || exit 0
  [ -f "$STATE_DIR/pinned" ] && exit 0
  token="$$-$RANDOM"
  echo "$token" >"$STATE_DIR/token"
  show
  (
    sleep "$DURATION"
    [ "$(cat "$STATE_DIR/token" 2>/dev/null)" = "$token" ] && [ ! -f "$STATE_DIR/pinned" ] && hide
  ) >/dev/null 2>&1 &
  ;;
esac
