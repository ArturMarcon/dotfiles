-------------------------------
-------- NVIDIA GPU -----------
-------------------------------

-- Hyprland and the apps render on the NVIDIA RTX 4050 instead of the Intel
-- iGPU. The monitors are all wired to the Intel GPU, so finished frames are
-- copied across to it for display.
--
-- If the session ever fails to start because of this, switch to a TTY
-- (Ctrl+Alt+F2), run `touch ~/.config/hypr/intel-only` and log in again:
-- everything goes back to the Intel GPU.

local function exists(path)
    local f = io.open(path, "r")
    if f then f:close() return true end
    return false
end

-- card0/card1 can swap between boots, so look the cards up by PCI address
local function card(pci)
    local p = io.popen("readlink -f /dev/dri/by-path/pci-" .. pci .. "-card")
    local path = p and p:read("*l") or ""
    if p then p:close() end
    return path
end

-- Read by autostart.lua to pick the wallpaper's video decoder
USE_NVIDIA = false

if not exists(os.getenv("HOME") .. "/.config/hypr/intel-only") then
    local nvidia = card("0000:01:00.0")
    local intel = card("0000:00:02.0")

    if nvidia ~= "" and intel ~= "" then
        -- The first card renders; the second is still used for its monitors
        hl.env("AQ_DRM_DEVICES", nvidia .. ":" .. intel)

        hl.env("LIBVA_DRIVER_NAME", "nvidia")
        hl.env("NVD_BACKEND", "direct")
        hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
        hl.env("GBM_BACKEND", "nvidia-drm")
        USE_NVIDIA = true
    end
end
