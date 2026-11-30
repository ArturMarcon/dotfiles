#!/usr/bin/env bash
# Switches the whole desktop between its two themes:
#   theme-apply.sh hyrule        Breath of the Wild (the forest)
#   theme-apply.sh hallownest    Hollow Knight (the kingdom below)
# The bar, desktop widgets, Inventory, wallpaper and lock screen follow
# ~/.local/state/desktop-theme on their own; this writes it and switches the
# apps that keep their colours elsewhere. Normally run by the bar's
# ThemeSwitcher while its veil covers the screens.
set -u
theme=${1:-}
case $theme in
    hyrule) scheme=Hyrule ;;
    hallownest) scheme=Hallownest ;;
    *) echo "usage: $0 hyrule|hallownest" >&2; exit 2 ;;
esac

cfg=${XDG_CONFIG_HOME:-$HOME/.config}
state=${XDG_STATE_HOME:-$HOME/.local/state}
mkdir -p "$state"
echo "$theme" > "$state/desktop-theme"

# kitty: point current-theme.conf at the theme, then make open windows reload
ln -sfn "themes/$theme.conf" "$cfg/kitty/current-theme.conf"
pkill -USR1 -x kitty

# fish: open shells notice the change at their next prompt (conf.d/hyrule.fish).
# No signal: a shell without a handler for it would simply quit.

# Firefox: its add-on theme to match, switched once Firefox is closed (it can't
# be from outside while it runs), so this waits for that in the background
setsid -f python3 "$(dirname "$0")/firefox-theme.py" >/dev/null 2>&1

# btop, wofi: picked up the next time they start
sed -i "s/^color_theme = .*/color_theme = \"$theme\"/" "$cfg/btop/btop.conf"
if grep -q '^style=' "$cfg/wofi/config"; then
    sed -i "s|^style=.*|style=$cfg/wofi/$theme.css|" "$cfg/wofi/config"
else
    echo "style=$cfg/wofi/$theme.css" >> "$cfg/wofi/config"
fi

# Qt and KDE apps (Dolphin): qt6ct's palette, and kdeglobals' colour groups
# copied from the scheme the way Plasma's colour settings would
sed -i "s|^color_scheme_path=.*|color_scheme_path=$cfg/qt6ct/colors/$theme.conf|" "$cfg/qt6ct/qt6ct.conf"
python3 - "$cfg/color-schemes/$scheme.colors" "$cfg/kdeglobals" "$scheme" <<'PY'
import configparser, sys
src, dst, name = sys.argv[1:]
def load(path):
    c = configparser.RawConfigParser(strict=False, interpolation=None)
    c.optionxform = str
    c.read(path)
    return c
scheme, glob = load(src), load(dst)
for section in scheme.sections():
    if section.startswith("Colors:"):
        if not glob.has_section(section): glob.add_section(section)
        for k, v in scheme.items(section): glob.set(section, k, v)
for section in ("General", "UiSettings"):
    if not glob.has_section(section): glob.add_section(section)
    glob.set(section, "ColorScheme", name)
import io
out = io.StringIO()
glob.write(out, space_around_delimiters=False)
with open(dst, "w") as f:
    f.write(out.getvalue().rstrip("\n") + "\n")
PY

# Hyprland: borders (hypr/colors.lua reads the theme) and the cursor
hyprctl reload config-only >/dev/null
cursor=$scheme
[ -d "$HOME/.local/share/icons/$cursor" ] || cursor=Hyrule
hyprctl setcursor "$cursor" 32 >/dev/null
sed -i "s/^gtk-cursor-theme-name=.*/gtk-cursor-theme-name=$cursor/" "$cfg/gtk-3.0/settings.ini"
exit 0
