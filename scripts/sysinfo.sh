#!/bin/sh
# Fast, dependency-free workstation telemetry probe for FvwmScript-CDEStatus
case "$1" in
  cpu)
    awk '{printf "CPU %3.1f", $1}' /proc/loadavg 2>/dev/null || echo "CPU ---"
    ;;
  mem)
    awk '
      /^MemTotal:/ {t=$2}
      /^MemAvailable:/ {a=$2}
      END {
        if (t > 0) printf "MEM %2d%%", int(((t-a)*100)/t);
        else print "MEM ---";
      }
    ' /proc/meminfo 2>/dev/null || echo "MEM ---"
    ;;
  bat)
    for b in /sys/class/power_supply/BAT*; do
      if [ -f "$b/capacity" ]; then
        cap=$(cat "$b/capacity" 2>/dev/null)
        st=$(cat "$b/status" 2>/dev/null)
        flag=""
        [ "$st" = "Charging" ] && flag="+"
        printf "BAT %s%%%s\n" "$cap" "$flag"
        exit 0
      fi
    done
    echo "PWR AC"
    ;;
  vol)
    if command -v pamixer >/dev/null 2>&1; then
      if [ "$(pamixer --get-mute 2>/dev/null)" = "true" ]; then
        echo "VOL MUT"
      else
        v=$(pamixer --get-volume 2>/dev/null)
        if [ -n "$v" ]; then
          printf "VOL %2s%%\n" "$v"
        else
          echo "VOL ---"
        fi
      fi
    else
      echo "VOL ---"
    fi
    ;;
  net)
    if command -v nmcli >/dev/null 2>&1; then
      line=$(nmcli -t -f TYPE,STATE,CONNECTION device status 2>/dev/null | awk -F: '$2=="connected" && ($1=="wifi" || $1=="ethernet") {print $1 ":" $3; exit}')
      if [ -n "$line" ]; then
        type="${line%%:*}"
        conn="${line#*:}"
        if [ "$type" = "wifi" ]; then
          printf "WF:%.10s\n" "$conn"
        else
          printf "ETH:%.9s\n" "$conn"
        fi
        exit 0
      fi
    fi
    for iface in /sys/class/net/*; do
      name="$(basename "$iface")"
      [ "$name" = "lo" ] && continue
      state="$(cat "$iface/operstate" 2>/dev/null)"
      if [ "$state" = "up" ]; then
        case "$name" in
          wl*) echo "WIFI UP" ;;
          *)   echo "ETH UP" ;;
        esac
        exit 0
      fi
    done
    echo "NET OFF"
    ;;
  im)
    if command -v fcitx5-remote >/dev/null 2>&1; then
      st="$(fcitx5-remote 2>/dev/null)"
      case "$st" in
        2) echo "IM:CN" ;;
        1) echo "IM:EN" ;;
        *) echo "IM:--" ;;
      esac
    else
      echo "IM:--"
    fi
    ;;
  host)
    uname -n | awk '{printf "%.14s", toupper($0)}'
    ;;
esac
