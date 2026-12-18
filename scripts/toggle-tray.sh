#!/bin/sh
# Toggle CDE Workstation System Tray (stalonetray)
if pgrep -x stalonetray >/dev/null 2>&1; then
    pkill -x stalonetray
elif command -v stalonetray >/dev/null 2>&1; then
    exec stalonetray -c "$HOME/.fvwm/stalonetrayrc"
else
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -u normal "CDE System Tray" "stalonetray is not installed yet (add pkgs.stalonetray in configuration.nix)."
    fi
fi
