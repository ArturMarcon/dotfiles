-----------------------
------ AUTOSTART ------
-----------------------

-- Wallpapers (quickshell/hyrule-wallpaper): the animation on the horizontal monitors,
-- a still on the vertical one, decoded and drawn on the GPU that Hyprland renders on
-- (nvidia.lua). On the Intel iGPU, Qt's start-up probe of CUDA, VDPAU and Vulkan
-- would keep the NVIDIA GPU awake, so those are hidden from it
local wallpaper = "qs -p /home/arturmarcon/.config/quickshell/hyrule-wallpaper/shell.qml"
if USE_NVIDIA then
  wallpaper = "QT_FFMPEG_DECODING_HW_DEVICE_TYPES=cuda " .. wallpaper
else
  wallpaper = "QT_FFMPEG_DECODING_HW_DEVICE_TYPES=vaapi CUDA_VISIBLE_DEVICES= VDPAU_DRIVER=none "
    .. "VK_DRIVER_FILES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json "
    .. "__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json "
    .. wallpaper
end

hl.on("hyprland.start", function ()
  hl.exec_cmd("awww-daemon")
  hl.exec_cmd("qs -p /home/arturmarcon/.config/quickshell/hyrule-bar/shell.qml")
  hl.exec_cmd(wallpaper)
  -- Firefox's theme, in case a theme switch was still waiting for it to close at logout
  hl.exec_cmd("python3 /home/arturmarcon/.config/quickshell/hyrule-bar/scripts/firefox-theme.py")
end)
