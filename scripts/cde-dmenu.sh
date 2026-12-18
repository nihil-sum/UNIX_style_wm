#!/bin/sh
# Launch dmenu_run styled to match the currently active CDE workstation palette
NB="${1:-#aeb2c3}"
NF="${2:-#111111}"
SB="${3:-#b24d7a}"
SF="${4:-#ffffff}"

exec dmenu_run \
    -fn "TeX Gyre Heros:bold:size=10" \
    -nb "$NB" -nf "$NF" \
    -sb "$SB" -sf "$SF" \
    -p "RUN >"
