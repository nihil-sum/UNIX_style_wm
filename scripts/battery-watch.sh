#!/bin/sh
# Lightweight laptop battery watchdog for CDE Workstation
# Sends low/critical alerts via notify-send (dunst) without spamming

PIDFILE="/tmp/cde-battery-watch-${USER}.pid"
if [ -f "$PIDFILE" ]; then
    OLD_PID="$(cat "$PIDFILE" 2>/dev/null)"
    if [ -n "$OLD_PID" ] && kill -0 "$OLD_PID" 2>/dev/null; then
        exit 0
    fi
fi
echo "$$" > "$PIDFILE"
trap 'rm -f "$PIDFILE"' EXIT INT TERM

WARNED_LOW=0
WARNED_CRIT=0

while true; do
    # Exit cleanly if the X11 session ends
    if [ -n "${DISPLAY:-}" ] && ! xset q >/dev/null 2>&1; then
        exit 0
    fi

    for b in /sys/class/power_supply/BAT*; do
        [ -f "$b/capacity" ] || continue
        cap="$(cat "$b/capacity" 2>/dev/null)"
        st="$(cat "$b/status" 2>/dev/null)"

        if [ "$st" = "Discharging" ] && [ -n "$cap" ]; then
            if [ "$cap" -le 7 ] && [ "$WARNED_CRIT" -eq 0 ]; then
                WARNED_CRIT=1
                WARNED_LOW=1
                if command -v notify-send >/dev/null 2>&1; then
                    notify-send -u critical -a "Power" "CRITICAL BATTERY ($cap%)" "Plug in AC power immediately or suspend the workstation."
                fi
            elif [ "$cap" -le 15 ] && [ "$WARNED_LOW" -eq 0 ]; then
                WARNED_LOW=1
                if command -v notify-send >/dev/null 2>&1; then
                    notify-send -u normal -a "Power" "Low Battery ($cap%)" "Battery is running low. Consider connecting AC power."
                fi
            fi
        else
            WARNED_LOW=0
            WARNED_CRIT=0
        fi
        break
    done

    sleep 60
done
