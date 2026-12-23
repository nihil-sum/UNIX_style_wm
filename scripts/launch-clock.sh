#!/bin/sh
# Dynamic wrapper for urclock so it always reads the active CDE palette colors on respawn
DELAY="${1:-0}"
[ "$DELAY" != "0" ] && sleep "$DELAY"

PALETTE="$HOME/.fvwm/palettes/current.fvwm"

BG="#e8e4d8"
FG="#1c1a16"

if [ -r "$PALETTE" ]; then
    p_bg=$(awk '/^InfoStoreAdd[[:space:]]+clock_bg[[:space:]]+/ { gsub(/"/, "", $3); print $3; exit }' "$PALETTE")
    p_fg=$(awk '/^InfoStoreAdd[[:space:]]+clock_fg[[:space:]]+/ { gsub(/"/, "", $3); print $3; exit }' "$PALETTE")
    [ -n "$p_bg" ] && BG="$p_bg"
    [ -n "$p_fg" ] && FG="$p_fg"
fi

exec urclock -fn fixed -nodate -update 30 -bg "$BG" -fg "$FG"
