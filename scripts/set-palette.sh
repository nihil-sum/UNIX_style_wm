#!/bin/sh
# Persist the selected CDE palette symlink and sync Fcitx5, Dunst, Stalonetray, and GTK2/GTK3 themes
PALETTE_DIR="$HOME/.fvwm/palettes"
FCITX_THEME="$HOME/.local/share/fcitx5/themes/cde-workstation/theme.conf"
DUNST_CONF="$HOME/.fvwm/dunstrc"
TRAY_CONF="$HOME/.fvwm/stalonetrayrc"
GTK_THEME_DIR="$HOME/.local/share/themes/CDE-Workstation"
XFILE_XRDB="$HOME/.fvwm/xfile-colors.xrdb"
NAME="${1:-solaris-cde}"

if [ -f "$PALETTE_DIR/$NAME.fvwm" ]; then
    ln -sf "$PALETTE_DIR/$NAME.fvwm" "$PALETTE_DIR/current.fvwm"
fi

case "$NAME" in
    solaris-cde)
        BG="#c2c5d4"; BG2="#aeb2c3"; TROUGH="#969bae"; BASE="#eef0f6"; FG="#101014"
        BD="#5c606e"; HI_BEVEL="#edeef5"; SH_BEVEL="#5c606e"
        ACCENT="#b24d7a"; ACCENT_HI="#de90b2"; ACCENT_SH="#5e223d"; SEP="#787c8c"
        XFILE_SEL="#d8aec2"
        ;;
    aix-workstation)
        BG="#c6cad2"; BG2="#b4b8c0"; TROUGH="#9ca2ac"; BASE="#f0f2f6"; FG="#101216"
        BD="#5e626a"; HI_BEVEL="#f0f2f6"; SH_BEVEL="#5e626a"
        ACCENT="#3a6591"; ACCENT_HI="#7aa6d1"; ACCENT_SH="#1c354f"; SEP="#787d88"
        XFILE_SEL="#9ebcd8"
        ;;
    motif-graphite)
        BG="#48505a"; BG2="#404750"; TROUGH="#2e343c"; BASE="#2b3138"; FG="#e8ecf0"
        BD="#22262b"; HI_BEVEL="#76808c"; SH_BEVEL="#1d2126"
        ACCENT="#46759c"; ACCENT_HI="#7db0d8"; ACCENT_SH="#213d54"; SEP="#646d78"
        XFILE_SEL="#3d6587"
        ;;
    solaris-terracotta|*)
        BG="#cec9bc"; BG2="#bfb9ab"; TROUGH="#a69f90"; BASE="#f4f1ea"; FG="#161412"
        BD="#645f54"; HI_BEVEL="#f5f2ea"; SH_BEVEL="#645f54"
        ACCENT="#b34d47"; ACCENT_HI="#de8e89"; ACCENT_SH="#61221e"; SEP="#827c6e"
        XFILE_SEL="#dfb5ae"
        ;;
esac

# 1. Sync Fcitx5 CDE Theme
mkdir -p "$(dirname "$FCITX_THEME")"
cat > "$FCITX_THEME" <<EOF
[Metadata]
Name=CDE Workstation
Version=1.0
Author=FVWM3 CDE Setup
Description=Classic Solaris / IBM AIX Motif CDE candidate panel theme

[InputPanel]
NormalColor=$FG
HighlightCandidateColor=#ffffff
HighlightColor=#ffffff
HighlightBackgroundColor=$ACCENT
PageButtonAlignment=Last Candidate
EnableBlur=False

[InputPanel/TextMargin]
Left=6
Right=6
Top=4
Bottom=4

[InputPanel/ContentMargin]
Left=4
Right=4
Top=4
Bottom=4

[InputPanel/Background]
Color=$BG
BorderColor=$BD
BorderWidth=2

[InputPanel/Background/Margin]
Left=2
Right=2
Top=2
Bottom=2

[InputPanel/Highlight]
Color=$ACCENT
BorderColor=$ACCENT_SH
BorderWidth=1

[InputPanel/Highlight/Margin]
Left=5
Right=5
Top=3
Bottom=3

[Menu]
NormalColor=$FG
HighlightCandidateColor=#ffffff

[Menu/Background]
Color=$BG
BorderColor=$BD
BorderWidth=2

[Menu/Highlight]
Color=$ACCENT
BorderColor=$ACCENT_SH
BorderWidth=1

[Menu/Separator]
Color=$SEP

[Menu/ContentMargin]
Left=4
Right=4
Top=4
Bottom=4

[Menu/TextMargin]
Left=6
Right=6
Top=4
Bottom=4
EOF
command -v fcitx5-remote >/dev/null 2>&1 && fcitx5-remote -r >/dev/null 2>&1 || true

# 2. Sync Dunst Notification Theme
cat > "$DUNST_CONF" <<EOF
# ==============================================================================
# CDE Workstation Dunst Configuration (auto-synced by ~/.fvwm/scripts/set-palette.sh)
# ==============================================================================

[global]
    monitor = 0
    follow = mouse
    width = (240, 340)
    height = (0, 220)
    origin = top-right
    offset = (14, 126)
    scale = 0
    notification_limit = 5

    progress_bar = true
    progress_bar_height = 10
    progress_bar_frame_width = 1
    progress_bar_min_width = 160
    progress_bar_max_width = 300
    progress_bar_corner_radius = 0

    indicate_hidden = yes
    transparency = 0
    separator_height = 2
    padding = 8
    horizontal_padding = 10
    text_icon_padding = 8
    frame_width = 2
    frame_color = "$BD"
    gap_size = 6
    separator_color = "$SEP"
    sort = yes

    font = TeX Gyre Heros Bold 9
    line_height = 2
    markup = full
    format = "<b>%s</b>\n%b"
    alignment = left
    vertical_alignment = center
    show_age_threshold = 60
    ellipsize = middle
    ignore_newline = no
    stack_duplicates = true
    hide_duplicate_count = false
    show_indicators = yes

    icon_position = left
    min_icon_size = 24
    max_icon_size = 36
    corner_radius = 0

    mouse_left_click = close_current
    mouse_middle_click = do_action, close_current
    mouse_right_click = close_all

[urgency_low]
    background = "$BG2"
    foreground = "$FG"
    frame_color = "$BD"
    highlight = "$ACCENT"
    timeout = 4

[urgency_normal]
    background = "$BG"
    foreground = "$FG"
    frame_color = "$BD"
    highlight = "$ACCENT"
    timeout = 6

[urgency_critical]
    background = "$ACCENT"
    foreground = "#ffffff"
    frame_color = "$ACCENT_SH"
    highlight = "#ffffff"
    timeout = 0
EOF

if pgrep -x dunst >/dev/null 2>&1; then
    pkill -x dunst >/dev/null 2>&1 || true
    nohup dunst -conf "$DUNST_CONF" >/dev/null 2>&1 &
fi

# 3. Sync Stalonetray Background
cat > "$TRAY_CONF" <<EOF
# ==============================================================================
# CDE Workstation System Tray (stalonetray) — auto-synced by set-palette.sh
# ==============================================================================
decorations none
transparent false
background "$BG2"
geometry 5x1-14+124
grow_gravity E
icon_gravity E
icon_size 20
slot_size 24
kludges force_icons_size
sticky true
skip_taskbar true
window_type normal
window_layer normal
EOF

if pgrep -x stalonetray >/dev/null 2>&1; then
    pkill -x stalonetray >/dev/null 2>&1 || true
    nohup stalonetray -c "$TRAY_CONF" >/dev/null 2>&1 &
fi

# 4. Sync Motif / CDE GTK3 & GTK2 Themes
mkdir -p "$GTK_THEME_DIR/gtk-3.0" "$GTK_THEME_DIR/gtk-2.0"

cat > "$GTK_THEME_DIR/gtk-3.0/gtk.css" <<EOF
/* ============================================================================
 * CDE Workstation GTK3 Theme (auto-synced by ~/.fvwm/scripts/set-palette.sh)
 * Authentic Solaris / IBM AIX Motif 3D chiseled bevels, 0px corner radius
 * ============================================================================ */

@define-color theme_bg_color $BG;
@define-color theme_fg_color $FG;
@define-color theme_base_color $BASE;
@define-color theme_text_color $FG;
@define-color theme_selected_bg_color $ACCENT;
@define-color theme_selected_fg_color #ffffff;
@define-color insensitive_bg_color $BG2;
@define-color insensitive_fg_color $SEP;
@define-color borders $BD;

@define-color cde_bg2 $BG2;
@define-color cde_trough $TROUGH;
@define-color cde_hi $HI_BEVEL;
@define-color cde_sh $SH_BEVEL;
@define-color cde_accent $ACCENT;
@define-color cde_accent_hi $ACCENT_HI;
@define-color cde_accent_sh $ACCENT_SH;

* {
    border-radius: 0px;
    -GtkScrollbar-has-backward-stepper: true;
    -GtkScrollbar-has-forward-stepper: true;
    outline-color: @cde_accent;
    outline-style: solid;
    outline-width: 1px;
    outline-offset: -2px;
}

window, dialog, .background {
    background-color: @theme_bg_color;
    color: @theme_fg_color;
}

/* Raised 3D Motif buttons */
button, .button {
    background-color: @theme_bg_color;
    background-image: none;
    color: @theme_fg_color;
    padding: 4px 10px;
    border-style: solid;
    border-width: 2px;
    border-top-color: @cde_hi;
    border-left-color: @cde_hi;
    border-right-color: @cde_sh;
    border-bottom-color: @cde_sh;
    box-shadow: none;
}

button:hover {
    background-color: @cde_bg2;
}

button:active, button:checked, button.suggested-action {
    border-top-color: @cde_sh;
    border-left-color: @cde_sh;
    border-right-color: @cde_hi;
    border-bottom-color: @cde_hi;
}

button:checked, button.suggested-action {
    background-color: @cde_accent;
    color: @theme_selected_fg_color;
    border-top-color: @cde_accent_sh;
    border-left-color: @cde_accent_sh;
    border-right-color: @cde_accent_hi;
    border-bottom-color: @cde_accent_hi;
}

button:disabled {
    color: @insensitive_fg_color;
    background-color: @insensitive_bg_color;
}

/* Headerbars & Toolbars */
headerbar, toolbar, .toolbar, menubar {
    background-color: @cde_bg2;
    background-image: none;
    color: @theme_fg_color;
    border-bottom: 2px solid @cde_sh;
    box-shadow: inset 0 1px 0 @cde_hi;
}

/* Menus */
menu, .menu, popover, .popover {
    background-color: @theme_bg_color;
    color: @theme_fg_color;
    border-style: solid;
    border-width: 2px;
    border-top-color: @cde_hi;
    border-left-color: @cde_hi;
    border-right-color: @cde_sh;
    border-bottom-color: @cde_sh;
    padding: 2px;
}

menuitem {
    padding: 4px 10px;
    color: @theme_fg_color;
}

menuitem:hover, menuitem:selected {
    background-color: @cde_accent;
    color: @theme_selected_fg_color;
}

separator {
    background-color: @cde_sh;
    min-height: 1px;
    min-width: 1px;
    margin: 3px 2px;
}

/* Sunken Motif text inputs, lists, views */
entry, textview, textview text, treeview.view, iconview, list, .view {
    background-color: @theme_base_color;
    color: @theme_text_color;
}

entry, scrolledwindow, frame > border {
    border-style: solid;
    border-width: 2px;
    border-top-color: @cde_sh;
    border-left-color: @cde_sh;
    border-right-color: @cde_hi;
    border-bottom-color: @cde_hi;
}

entry {
    padding: 4px 6px;
}

entry:focus {
    border-color: @cde_accent;
}

*:selected, treeview.view:selected, list row:selected, selection {
    background-color: @theme_selected_bg_color;
    color: @theme_selected_fg_color;
}

/* Notebooks / Tabs */
notebook > header {
    background-color: @cde_trough;
    border-bottom: 2px solid @cde_sh;
}

notebook > header > tabs > tab {
    background-color: @cde_bg2;
    color: @theme_fg_color;
    padding: 4px 10px;
    border-style: solid;
    border-width: 2px 2px 0 2px;
    border-top-color: @cde_hi;
    border-left-color: @cde_hi;
    border-right-color: @cde_sh;
}

notebook > header > tabs > tab:checked {
    background-color: @theme_bg_color;
    border-top-color: @cde_accent;
}

/* Classic Motif Scrollbars */
scrollbar {
    background-color: @cde_trough;
    border: 1px solid @cde_sh;
}

scrollbar slider {
    background-color: @theme_bg_color;
    min-width: 12px;
    min-height: 12px;
    border-style: solid;
    border-width: 2px;
    border-top-color: @cde_hi;
    border-left-color: @cde_hi;
    border-right-color: @cde_sh;
    border-bottom-color: @cde_sh;
}

scrollbar slider:hover {
    background-color: @cde_bg2;
}

/* Progressbars & Scales */
progressbar trough, scale trough {
    background-color: @cde_trough;
    border-style: solid;
    border-width: 1px;
    border-top-color: @cde_sh;
    border-left-color: @cde_sh;
    border-right-color: @cde_hi;
    border-bottom-color: @cde_hi;
    min-height: 10px;
}

progressbar progress, scale highlight {
    background-color: @cde_accent;
}

scale slider {
    background-color: @theme_bg_color;
    min-width: 14px;
    min-height: 14px;
    border-style: solid;
    border-width: 2px;
    border-top-color: @cde_hi;
    border-left-color: @cde_hi;
    border-right-color: @cde_sh;
    border-bottom-color: @cde_sh;
}

/* Checkboxes & Radio buttons */
check, radio {
    background-color: @theme_base_color;
    border-style: solid;
    border-width: 2px;
    border-top-color: @cde_sh;
    border-left-color: @cde_sh;
    border-right-color: @cde_hi;
    border-bottom-color: @cde_hi;
    min-width: 14px;
    min-height: 14px;
}

check:checked, radio:checked {
    background-color: @cde_accent;
    color: #ffffff;
}

tooltip, tooltip.background {
    background-color: @theme_bg_color;
    color: @theme_fg_color;
    border: 2px solid @borders;
}
EOF

cat > "$GTK_THEME_DIR/gtk-2.0/gtkrc" <<EOF
# CDE Workstation GTK2 Theme (auto-synced by set-palette.sh)
gtk-color-scheme = "bg_color:$BG\nfg_color:$FG\nbase_color:$BASE\ntext_color:$FG\nselected_bg_color:$ACCENT\nselected_fg_color:#ffffff\ntooltip_bg_color:$BG\ntooltip_fg_color:$FG"

style "cde-default" {
    xthickness = 2
    ythickness = 2

    bg[NORMAL]        = @bg_color
    bg[PRELIGHT]      = "$BG2"
    bg[ACTIVE]        = "$TROUGH"
    bg[SELECTED]      = @selected_bg_color
    bg[INSENSITIVE]   = "$BG2"

    fg[NORMAL]        = @fg_color
    fg[PRELIGHT]      = @fg_color
    fg[ACTIVE]        = @fg_color
    fg[SELECTED]      = @selected_fg_color
    fg[INSENSITIVE]   = "$SEP"

    base[NORMAL]      = @base_color
    base[PRELIGHT]    = @selected_bg_color
    base[ACTIVE]      = @selected_bg_color
    base[SELECTED]    = @selected_bg_color
    base[INSENSITIVE] = "$BG2"

    text[NORMAL]      = @text_color
    text[PRELIGHT]    = @selected_fg_color
    text[ACTIVE]      = @selected_fg_color
    text[SELECTED]    = @selected_fg_color
    text[INSENSITIVE] = "$SEP"
}

class "GtkWidget" style "cde-default"
EOF

# 5. Sync XFile (Motif) CDE Colors
cat > "$XFILE_XRDB" <<EOF
! CDE Workstation XFile (Motif) Colors — auto-synced by set-palette.sh ($NAME)
XFile*background: $BG
XFile*foreground: $FG
XFile*troughColor: $TROUGH
XFile*armColor: $BG2
XFile*selectColor: $ACCENT
XFile*highlightColor: $ACCENT
XFile*XmTextField.background: $BASE
XFile*XmTextField.foreground: $FG
XFile*XmText.background: $BASE
XFile*XmText.foreground: $FG
XFile*FileList.background: $BASE
XFile*FileList.foreground: $FG
XFile*FileList.selectColor: $XFILE_SEL
xfileProgressDialog*background: $BG
xfileProgressDialog*foreground: $FG
xfileMountDialog*background: $BG
xfileMountDialog*foreground: $FG
EOF

if command -v xrdb >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
    xrdb -nocpp -merge "$XFILE_XRDB" 2>/dev/null || true
fi
