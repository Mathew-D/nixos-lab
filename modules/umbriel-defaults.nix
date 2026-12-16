{ pkgs, ... }:

{
  # Deploy global default umbriel configuration to /etc/xdg/umbriel/
  # Umbriel searches: $XDG_CONFIG_HOME, $XDG_CONFIG_DIRS, then packaged defaults
  # This makes it available as a global default while allowing per-user overrides
  environment.etc."xdg/umbriel/config.toml" = {
    text = ''
      # Umbriel Global Default Configuration
      # Users can override with ~/.config/umbriel/config.toml
      [include.optional]
      files = [
        "~/.config/umbriel/noctalia.toml",
      ]

      [general]
      autostart = ["noctalia"]
      mod_key = "Super"
      xwayland = true
      show_cheatsheet = false
      focus_on_activate = false
      honor_restored_maximize = false

      [environment]
      XDG_SESSION_CLASS = "user"
      ELECTRON_OZONE_PLATFORM_HINT = "wayland"

      [colors]
      background = "#16161DF0"
      text_primary = "#E0DEF4FF"
      text_muted = "#908CAAFF"
      accent_primary = "#9CCFD8FF"
      accent_secondary = "#31748FFF"
      warning = "#F6C177FF"
      error = "#EB6F92FF"
      insert_hint = "#31748F80"
      backdrop = "#000000FF"
      shadow = "#00000088"

      [colors.border]
      focused = "#9CCFD8FF"
      unfocused = "#524F67FF"
      outer = "#00000000"

      [colors.overview]
      background_tint = "#524F6788"
      workspace_background = "#00000044"

      [output.DP-1]
      mode = "highest_refresh"

     [appearance]
      prefer_no_csd = false
      border_width = 1
      outer_border_width = 0
      corner_radius = 16

      [appearance.title_bar]
      mode = "on"
      height = 32
      font = "sans 11"
      title_align = "left"
      button_position = "right"
      button_gap = 10
      button_padding = 8
      button_corner_radius = 8

      [appearance.blur]
      enabled = true
      optimized = true
      passes = 2
      radius = 5
      noise = 0.03
      brightness = 0.9
      contrast = 0.9
      saturation = 1.0

      [appearance.shadow]
      enabled = true
      softness = 20
      offset_x = 0
      offset_y = 10

      [layout]
      mode = "scrolling"
      gap = 16
      extent_presets = [0.333, 0.5, 0.667]

      [layout.scrolling]
      default_extent_fraction = 1.0
      center_underfull_strip = true

      [[workspace]]
      index = 1
      layout.mode = "stacking"

      [[workspace]]
      index = 2
      layout.mode = "scrolling"

      [input]

      [input.keyboard]
      layout = "us"

      [input.mouse]
      accel_profile = "flat"
      sensitivity = 0.0
      scroll_factor = 1.0

      [input.focus]
      follows_mouse = "off"
      hover_raises = false
      refocus_raises = false

      [input.touch]
      map_to_output = "eDP-1"

      [input.tablet]
      map_to_output = "eDP-1"

      # Keybindings
      [keybinds]
      "Mod+Return" = "spawn foot"
      "Mod+Q" = "window-close"
      "Mod+Escape" = "session-quit"
      "Mod+J" = "window-focus-down"
      "Mod+K" = "window-focus-up"
      "Mod+L" = "spawn noctalia msg session lock"
      "Mod+Left" = "window-focus-left"
      "Mod+Down" = "window-focus-down"
      "Mod+Up" = "window-focus-up"
      "Mod+Right" = "window-focus-right"
      "Mod+Shift+Left" = "column-move-left"
      "Mod+Shift+Down" = "window-move-down"
      "Mod+Shift+Up" = "window-move-up"
      "Mod+Shift+Right" = "column-move-right"
     # Noctalia Window Switcher
      "Alt+Tab" = "spawn noctalia msg window-switcher hold"
      "Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse"
      "Mod+1" = "workspace-switch --index 1"
      "Mod+2" = "workspace-switch --index 2"
      "Mod+3" = "workspace-switch --index 3"
      "Mod+4" = "workspace-switch --index 4"
      "Mod+5" = "workspace-switch --index 5"
      "Mod+6" = "workspace-switch --index 6"
      "Mod+7" = "workspace-switch --index 7"
      "Mod+8" = "workspace-switch --index 8"
      "Mod+9" = "workspace-switch --index 9"
      "Mod+Shift+1" = "window-move-to-workspace --index 1"
      "Mod+Shift+2" = "window-move-to-workspace --index 2"
      "Mod+Shift+3" = "window-move-to-workspace --index 3"
      "Mod+Shift+4" = "window-move-to-workspace --index 4"
      "Mod+Shift+5" = "window-move-to-workspace --index 5"
      "Mod+Shift+6" = "window-move-to-workspace --index 6"
      "Mod+Shift+7" = "window-move-to-workspace --index 7"
      "Mod+Shift+8" = "window-move-to-workspace --index 8"
      "Mod+Shift+9" = "window-move-to-workspace --index 9"
      "Mod+O" = "overview-toggle"
      "Mod+R" = "window-cycle-primary-extent"
      "Mod+A" = "window-set-primary-extent 0.333"
      "Mod+S" = "window-set-primary-extent 0.5"
      "Mod+F" = "window-set-primary-extent 1.0"
      "Mod+Space" = "window-toggle-floating"
      "Mod+I" = "workspace-next"
      "Mod+U" = "workspace-previous"
      "Mod+T" = "spawn foot"
      "Mod+E" = "spawn luciole"
      "Mod+C" = "spawn code"
      "Mod+B" = "spawn firefox"
      "Mod+D" = "spawn noctalia msg panel-toggle launcher"
      "Mod+Z" = "spawn noctalia msg panel-toggle launcher /emo"
      "Mod+V" = "spawn noctalia msg panel-toggle clipboard"
      "Mod+W" = "spawn noctalia msg panel-toggle wallpaper"
      "Mod+X" = "spawn noctalia msg bar-toggle"
      "Mod+grave" = "spawn noctalia msg mic-mute"
      "Mod+Alt+P" = "spawn wl-mirror --fullscreen-output DP-1 eDP-1"
      "Print" = "spawn noctalia msg screenshot-region"
      "Ctrl+Print" = "spawn noctalia msg screenshot-fullscreen"
      "Alt+Print" = "spawn noctalia msg screenshot-region"
      "XF86AudioRaiseVolume" = "spawn noctalia msg volume-up 1"
      "XF86AudioLowerVolume" = "spawn noctalia msg volume-down 1"
      "XF86AudioMute" = "spawn noctalia msg volume-mute"
      "XF86AudioMicMute" = "spawn noctalia msg mic-mute"
      "XF86AudioMedia" = "spawn playerctl play-pause"
      "XF86AudioPlay" = "spawn playerctl play-pause"
      "XF86AudioNext" = "spawn playerctl next"
      "XF86AudioPrev" = "spawn playerctl previous"
      "XF86MonBrightnessUp" = "spawn brightnessctl --class=backlight set +10%"
      "XF86MonBrightnessDown" = "spawn brightnessctl --class=backlight set 10%-"
    '';
  };
}

