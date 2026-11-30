-- Window border colours for the desktop theme in ~/.local/state/desktop-theme
-- (written by quickshell/hyrule-bar/scripts/theme-apply.sh, which reloads this)
local theme = "hyrule"
local f = io.open(os.getenv("HOME") .. "/.local/state/desktop-theme", "r")
if f then
  if (f:read("*l") or ""):match("hallownest") then theme = "hallownest" end
  f:close()
end

if theme == "hallownest" then
  background = "rgb(0b141b)"   -- void
  color11 = "rgb(e6eaf4)"      -- soul white
  color14 = "rgb(6f8fc0)"      -- cathedral blue
else
  background = "rgb(091d1a)"   -- deep forest shadow
  color11 = "rgb(c8df7c)"      -- sunlit lime
  color14 = "rgb(7cc8b4)"      -- shrine teal
end
