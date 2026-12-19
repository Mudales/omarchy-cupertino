-- Cupertino's half that only Hyprland can do: the frost behind glass surfaces
-- and how see-through windows are. Loaded at the end of ~/.config/hypr/hyprland.lua
-- so it wins over Omarchy's Glassy toggles.
hl.config({
  -- A hair of space between windows (1px a side), none at the screen's edges.
  general = { gaps_in = 1, gaps_out = 0 },
  decoration = {
    blur = { enabled = true, size = 5, passes = 2, brightness = 1.0, contrast = 1.0, vibrancy = 0.35, noise = 0.0, popups = true },
  },
})

-- Clear glass: a light frost, down to nearly transparent pixels.
hl.layer_rule({
  match = { namespace = "^(desktop-cards|omarchy-bar|omarchy-dock|omarchy-dock-apps|omarchy-menu|omarchy-notifications|omarchy-osd|omarchy-polkit|omarchy-clipboard|omarchy-emojis|omarchy-image-selector|omarchy-keyboard-panel)$" },
  blur = true,
  ignore_alpha = 0.2,
})

o.window(".*", { opacity = "0.88 0.82" })
