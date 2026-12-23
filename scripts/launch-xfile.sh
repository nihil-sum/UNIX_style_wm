#!/bin/sh
# Launch XFile (Motif file manager) — uses system xfile if installed, else local Nix build
if command -v xfile >/dev/null 2>&1; then
    exec xfile "$@"
elif [ -x "$HOME/repos/xfile/result/bin/xfile" ]; then
    exec "$HOME/repos/xfile/result/bin/xfile" "$@"
elif command -v pcmanfm >/dev/null 2>&1; then
    exec pcmanfm "$@"
fi
