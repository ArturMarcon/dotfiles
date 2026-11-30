-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- Qt apps (Dolphin, ...) take their palette, style and icons from qt6ct
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-- Cursor theme for the desktop theme in ~/.local/state/desktop-theme: Hyrule, or
-- Hallownest (both built by ~/.config/hyrule-cursor/build.py, the second with
-- --hallownest); quickshell/hyrule-bar/scripts/theme-apply.sh switches it live
local cursor = "Hyrule"
local state = io.open(os.getenv("HOME") .. "/.local/state/desktop-theme", "r")
if state then
    if (state:read("*l") or ""):match("hallownest") then cursor = "Hallownest" end
    state:close()
end
hl.env("XCURSOR_THEME", cursor)
hl.env("XCURSOR_SIZE", "32")
