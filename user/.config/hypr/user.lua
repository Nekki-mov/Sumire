-- --- hypr/user.lua --------------------------------------------------------
-- Your Hyprland overrides, in Ryoku's `hl` Lua API. Loaded LAST, so anything
-- here wins over Ryoku's defaults and over Ryoku Settings. Updates never touch
-- it. Reach for it only for raw config the GUI does not expose.
--
-- --- who owns what --------------------------------------------------------
--   Ryoku defaults   the base modules           replaced by updates   don't edit
--   Ryoku Settings   settings.lua, rebinds.lua  the GUI writes these  edit in-app
--   you              this file (edit it here); whole-file forks in user_edits  yours
--
-- --- take over a whole module ---------------------------------------------
-- Copy it into the overlay at the same path and edit there, e.g.
--   ~/.config/ryoku/user_edits/hypr/modules/binds.lua
-- You then own that file: `ryoku doctor` warns when an update changes the
-- original, and `ryoku reset hypr/modules/binds.lua` hands it back.
--
-- --- examples -------------------------------------------------------------
-- hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("kitty"))
-- hl.window_rule({ name = "float-mpv", match = { class = "mpv" }, float = true })
-- hl.config({ general = { border_size = 3 } })

-- Sumire: Intel-only compositor
hl.env("AQ_DRM_DEVICES", "/dev/dri/igpu")

-- Sumire: prevent NVIDIA EGL probing
hl.env("__EGL_VENDOR_LIBRARY_FILENAMES", "/usr/share/glvnd/egl_vendor.d/50_mesa.json")

-- KDE dynamic theme integration
hl.env("QT_QPA_PLATFORMTHEME", "kde")

-- Sumire Optimus control panel
hl.window_rule({
    name = "sumire-optimus",
    match = {
        class = "^org[.]quickshell$",
        title = "^Sumire - Optimus$"
    },
    float = true,
    center = true,
    size = { 480, 560 }
})

-- Makoto system diagnostics
hl.window_rule({
    name = "sumire-makoto",
    match = {
        class = "^org[.]quickshell$",
        title = "^Makoto - Sumire$"
    },
    float = true,
    center = true,
    size = { 800, 550 }
})
