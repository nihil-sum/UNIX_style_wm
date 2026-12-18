#!/bin/sh
# Dynamically build the FVWM Wallpapers menu from ~/.fvwm/wallpapers/
WALL_DIR="$HOME/.fvwm/wallpapers"

echo 'DestroyMenu recreate MenuWallpapers'
echo 'AddToMenu MenuWallpapers "WORKSTATION WALLPAPERS" Title'
echo '+ DynamicPopupAction PipeRead `$[FVWM_USERDIR]/scripts/menu-wallpapers.sh`'

if [ -d "$WALL_DIR" ]; then
    found=0
    for f in "$WALL_DIR"/*.png "$WALL_DIR"/*.jpg "$WALL_DIR"/*.jpeg "$WALL_DIR"/*.webp; do
        [ -f "$f" ] || continue
        found=1
        base="$(basename "$f")"
        label="${base%.*}"
        case "$label" in
            solaris-teal-geometric) label="Solaris SPARC Teal (Geometric)" ;;
            ibm-aix-stripes)        label="IBM AIX Cobalt (Pinstripes)" ;;
            unix-cad-topography)    label="Unix CAD Wireframe (Topography)" ;;
            *)
                label="$(printf '%s' "$label" | tr '_-' '  ')"
                ;;
        esac
        printf '+ "%s" FuncSetWallpaper "%s"\n' "$label" "$base"
    done
    if [ "$found" -eq 0 ]; then
        echo '+ "(Drop .png/.jpg in ~/.fvwm/wallpapers)" Nop'
    fi
fi

echo '+ "" Nop'
echo '+ "Switch to XBM Pattern Backdrops" Popup MenuBackdrops'
