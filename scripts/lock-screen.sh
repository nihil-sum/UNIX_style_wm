#!/bin/sh
# CDE Workstation Screen Locker (uses i3lock/slock/xlock with active palette color, falls back safely)
PALETTE="$HOME/.fvwm/palettes/current.fvwm"
BG_HEX="3b5d61"

if [ -r "$PALETTE" ]; then
    p_bg=$(awk '/^InfoStoreAdd[[:space:]]+bg_bg[[:space:]]+/ { gsub(/["#]/, "", $3); print $3; exit }' "$PALETTE")
    [ -n "$p_bg" ] && BG_HEX="$p_bg"
fi

# Prevent duplicate locker instances
if pgrep -x i3lock >/dev/null 2>&1 || pgrep -x slock >/dev/null 2>&1; then
    exit 0
fi

# Pass --nofork when called by xss-lock
NOFORK=""
if [ "${1:-}" = "--nofork" ]; then
    NOFORK="-n"
fi

if command -v i3lock >/dev/null 2>&1; then
    exec i3lock $NOFORK -c "$BG_HEX" -e -f
elif command -v slock >/dev/null 2>&1; then
    exec slock
elif command -v xlock >/dev/null 2>&1; then
    exec xlock -mode blank
else
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -u normal "CDE Screen Lock" "No locker installed (install i3lock/slock). Blanking display only."
    fi
    exec xset dpms force off
fi
