#!/bin/sh
# Auto-configure laptop display (eDP-1) and external NVIDIA HDMI output (HDMI-1-0)
# - Ensures Reverse PRIME provider association (NVIDIA-G0 -> modesetting) when needed
# - Enables HDMI-1-0 at 1920x1080@60Hz extended to the right of primary eDP-1 if plugged in
# - Falls back cleanly to single-display eDP-1 when HDMI-1-0 is disconnected

command -v xrandr >/dev/null 2>&1 || exit 0

INTERNAL="eDP-1"
EXTERNAL="HDMI-1-0"

# Bind NVIDIA Reverse PRIME sink output to Intel modesetting source if not already associated
PROVIDERS="$(xrandr --listproviders 2>/dev/null || true)"
if printf '%s\n' "$PROVIDERS" | grep -q 'name:NVIDIA-G0' \
   && printf '%s\n' "$PROVIDERS" | grep -q 'name:modesetting' \
   && printf '%s\n' "$PROVIDERS" | grep 'name:NVIDIA-G0' | grep -q 'associated providers: 0'; then
    xrandr --setprovideroutputsource NVIDIA-G0 modesetting 2>/dev/null || true
fi

XRANDR_OUT="$(xrandr --query 2>/dev/null || true)"

if printf '%s\n' "$XRANDR_OUT" | grep -q "^${EXTERNAL} connected"; then
    xrandr --output "$INTERNAL" --primary --auto \
           --output "$EXTERNAL" --mode 1920x1080 --rate 60.00 --right-of "$INTERNAL" 2>/dev/null \
    || xrandr --output "$INTERNAL" --primary --auto \
              --output "$EXTERNAL" --auto --right-of "$INTERNAL"
elif printf '%s\n' "$XRANDR_OUT" | grep -q "^${EXTERNAL} "; then
    xrandr --output "$INTERNAL" --primary --auto \
           --output "$EXTERNAL" --off
else
    xrandr --output "$INTERNAL" --primary --auto
fi
