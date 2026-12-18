#!/bin/sh
# Unified CDE Background Manager:
# - Supports XBM tiled backdrops and feh image wallpapers
# - Supports optional classic CDE per-workspace backdrops (0_0, 1_0, 0_1, 1_1)
FVWM_DIR="$HOME/.fvwm"
BACKDROP_DIR="$FVWM_DIR/backdrops"
WALLPAPER_DIR="$FVWM_DIR/wallpapers"
STATE_FILE="$FVWM_DIR/background.mode"
PER_WS_FLAG="$FVWM_DIR/per-workspace-bg.enabled"

MODE="${1:-restore}"
ARG="${2:-}"
BG_FG="${3:-#4c7780}"
BG_BG="${4:-#3d6269}"
WS_ID="${5:-}"

apply_xbm() {
    pat="$1"
    fg="$2"
    bg="$3"
    [ -f "$BACKDROP_DIR/$pat.xbm" ] || pat="weave"
    ln -sf "$BACKDROP_DIR/$pat.xbm" "$BACKDROP_DIR/current.xbm"
    if [ "$pat" = "solid" ]; then
        exec xsetroot -solid "$bg"
    else
        exec xsetroot -bitmap "$BACKDROP_DIR/$pat.xbm" -fg "$fg" -bg "$bg"
    fi
}

apply_wallpaper() {
    wp="$1"
    [ -f "$wp" ] || wp="$WALLPAPER_DIR/$wp"
    if [ -f "$wp" ]; then
        exec feh --no-fehbg --bg-fill "$wp"
    fi
}

default_ws_pattern() {
    case "$1" in
        1_0) echo "circuit" ;;
        0_1) echo "lattice" ;;
        1_1) echo "paver" ;;
        0_0|*) echo "weave" ;;
    esac
}

apply_state_file() {
    sf="$1"
    fg="$2"
    bg="$3"
    fallback_pat="${4:-weave}"
    if [ -f "$sf" ]; then
        SAVED="$(cat "$sf")"
        case "$SAVED" in
            wallpaper:*)
                WP="${SAVED#wallpaper:}"
                apply_wallpaper "$WP"
                ;;
            backdrop:*)
                PAT="${SAVED#backdrop:}"
                apply_xbm "$PAT" "$fg" "$bg"
                ;;
        esac
    fi
    apply_xbm "$fallback_pat" "$fg" "$bg"
}

case "$MODE" in
    wallpaper)
        if [ -f "$ARG" ] || [ -f "$WALLPAPER_DIR/$ARG" ]; then
            if [ -f "$PER_WS_FLAG" ] && [ -n "$BG_FG" ] && [ "${BG_FG#\#}" = "$BG_FG" ]; then
                # Called as: wallpaper <file> <ws_id>
                WS_ID="$BG_FG"
                printf 'wallpaper:%s\n' "$ARG" > "$FVWM_DIR/background.ws.${WS_ID}.mode"
            else
                printf 'wallpaper:%s\n' "$ARG" > "$STATE_FILE"
                if [ -f "$PER_WS_FLAG" ] && [ -n "$WS_ID" ]; then
                    printf 'wallpaper:%s\n' "$ARG" > "$FVWM_DIR/background.ws.${WS_ID}.mode"
                fi
            fi
            apply_wallpaper "$ARG"
        fi
        ;;
    backdrop)
        [ -n "$ARG" ] || ARG="weave"
        if [ -f "$PER_WS_FLAG" ] && [ -n "$WS_ID" ]; then
            printf 'backdrop:%s\n' "$ARG" > "$FVWM_DIR/background.ws.${WS_ID}.mode"
        else
            printf 'backdrop:%s\n' "$ARG" > "$STATE_FILE"
        fi
        apply_xbm "$ARG" "$BG_FG" "$BG_BG"
        ;;
    toggle-per-ws)
        # Called as: toggle-per-ws <ws_id> <bg_fg> <bg_bg>
        ws="${ARG:-0_0}"
        if [ -f "$PER_WS_FLAG" ]; then
            rm -f "$PER_WS_FLAG"
            if command -v notify-send >/dev/null 2>&1; then
                notify-send -a "Style Manager" -t 3000 "CDE Backdrops" "Per-Workspace Backdrops: OFF (shared across all 4 workspaces)"
            fi
            apply_state_file "$STATE_FILE" "$BG_FG" "$BG_BG" "weave"
        else
            touch "$PER_WS_FLAG"
            if command -v notify-send >/dev/null 2>&1; then
                notify-send -a "Style Manager" -t 3000 "CDE Backdrops" "Per-Workspace Backdrops: ON (each workspace keeps its own backdrop)"
            fi
            apply_state_file "$FVWM_DIR/background.ws.${ws}.mode" "$BG_FG" "$BG_BG" "$(default_ws_pattern "$ws")"
        fi
        ;;
    page)
        # Fast no-op unless per-workspace backdrops are enabled
        [ -f "$PER_WS_FLAG" ] || exit 0
        ws="${ARG:-0_0}"
        apply_state_file "$FVWM_DIR/background.ws.${ws}.mode" "$BG_FG" "$BG_BG" "$(default_ws_pattern "$ws")"
        ;;
    restore|*)
        # Supports:
        #   restore <bg_fg> <bg_bg>
        #   restore <bg_fg> <bg_bg> <ws_id>
        if [ "$MODE" = "restore" ]; then
            FG_ARG="${2:-#4c7780}"
            BG_ARG="${3:-#3d6269}"
            WS_ARG="${4:-0_0}"
            if [ -f "$PER_WS_FLAG" ]; then
                apply_state_file "$FVWM_DIR/background.ws.${WS_ARG}.mode" "$FG_ARG" "$BG_ARG" "$(default_ws_pattern "$WS_ARG")"
            else
                apply_state_file "$STATE_FILE" "$FG_ARG" "$BG_ARG" "weave"
            fi
        else
            apply_state_file "$STATE_FILE" "$BG_FG" "$BG_BG" "weave"
        fi
        ;;
esac
