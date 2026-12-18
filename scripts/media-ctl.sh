#!/bin/sh
# Media & Backlight control with instant Dunst OSD feedback
ACTION="${1:-}"

notify_osd() {
    tag="$1"
    title="$2"
    val="$3"
    body="$4"
    if command -v notify-send >/dev/null 2>&1; then
        if [ -n "$val" ]; then
            notify-send -a "Workstation" -t 1500 \
                -h "string:x-dunst-stack-tag:$tag" \
                -h "int:value:$val" \
                "$title" "$body"
        else
            notify-send -a "Workstation" -t 1500 \
                -h "string:x-dunst-stack-tag:$tag" \
                "$title" "$body"
        fi
    fi
}

case "$ACTION" in
    vol-up)
        pamixer -i 5
        vol="$(pamixer --get-volume 2>/dev/null)"
        notify_osd "cde-vol" "Audio Volume" "$vol" "Volume: ${vol}%"
        ;;
    vol-down)
        pamixer -d 5
        vol="$(pamixer --get-volume 2>/dev/null)"
        notify_osd "cde-vol" "Audio Volume" "$vol" "Volume: ${vol}%"
        ;;
    vol-mute)
        pamixer -t
        if [ "$(pamixer --get-mute 2>/dev/null)" = "true" ]; then
            notify_osd "cde-vol" "Audio Volume" "0" "Muted"
        else
            vol="$(pamixer --get-volume 2>/dev/null)"
            notify_osd "cde-vol" "Audio Volume" "$vol" "Unmuted (${vol}%)"
        fi
        ;;
    bright-up)
        brightnessctl set +5% >/dev/null 2>&1
        pct="$(brightnessctl -m 2>/dev/null | awk -F, '{gsub(/%/,"",$4); print $4}')"
        notify_osd "cde-bright" "Display Backlight" "$pct" "Brightness: ${pct}%"
        ;;
    bright-down)
        brightnessctl set 5%- >/dev/null 2>&1
        pct="$(brightnessctl -m 2>/dev/null | awk -F, '{gsub(/%/,"",$4); print $4}')"
        notify_osd "cde-bright" "Display Backlight" "$pct" "Brightness: ${pct}%"
        ;;
esac
