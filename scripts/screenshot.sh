#!/bin/sh
# CDE Workstation Screenshot Helper: avoids menu pointer-grab race, saves file + copies to clipboard + notifies
MODE="${1:-full}"
OUT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$OUT_DIR"

STAMP="$(date +%Y%m%d-%H%M%S)"
FILE="$OUT_DIR/shot-$STAMP.png"

case "$MODE" in
    menu-full)
        sleep 0.25
        maim "$FILE" || exit 1
        LABEL="Full screen"
        ;;
    menu-region)
        sleep 0.25
        maim -s "$FILE" || exit 1
        LABEL="Selected region"
        ;;
    region)
        maim -s "$FILE" || exit 1
        LABEL="Selected region"
        ;;
    full|*)
        maim "$FILE" || exit 1
        LABEL="Full screen"
        ;;
esac

if [ -s "$FILE" ]; then
    if command -v xclip >/dev/null 2>&1; then
        xclip -selection clipboard -t image/png -i "$FILE"
    fi
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -a "Screenshot" -t 3500 "CDE Screenshot Captured" "$LABEL copied to clipboard & saved:\n$FILE"
    fi
else
    rm -f "$FILE"
fi
