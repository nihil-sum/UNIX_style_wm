#!/bin/sh
# Sync ~/.xinitrc, ~/.xprofile, ~/.Xresources, and CDE theme snapshots into ~/.fvwm/dotfiles-backup/ and commit
set -e
REPO="$HOME/.fvwm"
SNAP="$REPO/dotfiles-backup"
mkdir -p "$SNAP"

[ -f "$HOME/.xinitrc" ] && cp "$HOME/.xinitrc" "$SNAP/xinitrc"
[ -f "$HOME/.xprofile" ] && cp "$HOME/.xprofile" "$SNAP/xprofile"
[ -f "$HOME/.Xresources" ] && cp "$HOME/.Xresources" "$SNAP/Xresources"

cd "$REPO"
if [ ! -d .git ]; then
    git init -b main
fi

git add -A
if ! git diff --cached --quiet; then
    MSG="${1:-Snapshot CDE FVWM3 workstation config ($(date +%Y-%m-%d\ %H:%M))}"
    git -c user.name="nihil" -c user.email="nihil@nixos" commit -m "$MSG"
fi
