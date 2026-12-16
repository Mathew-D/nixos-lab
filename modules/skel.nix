{ config, pkgs, ... }:

{
  environment.etc = {
    # Foot terminal configuration
  #  "skel/.config/foot/foot.ini".text = builtins.readFile ./skel/foot/foot.ini;
  #  "skel/.config/foot/dank-colors.ini".text = builtins.readFile ./skel/foot/dank-colors.ini;
    "skel/.config/foot/themes/noctalia".text = builtins.readFile ./skel/foot/themes/noctalia;

    # Niri configuration (window manager)
    "skel/.config/niri/config.kdl".text = builtins.readFile ./skel/niri/config.kdl;
    "skel/.config/niri/noctalia.kdl".text = builtins.readFile ./skel/niri/noctalia.kdl;
    "skel/.config/niri/src/animations.kdl".text = builtins.readFile ./skel/niri/src/animations.kdl;
    "skel/.config/niri/src/binds.kdl".text = builtins.readFile ./skel/niri/src/binds.kdl;
    "skel/.config/niri/src/input.kdl".text = builtins.readFile ./skel/niri/src/input.kdl;
    "skel/.config/niri/src/layout.kdl".text = builtins.readFile ./skel/niri/src/layout.kdl;
    "skel/.config/niri/src/misc.kdl".text = builtins.readFile ./skel/niri/src/misc.kdl;
    "skel/.config/niri/src/rules.kdl".text = builtins.readFile ./skel/niri/src/rules.kdl;
    "skel/.config/niri/src/spawn.kdl".text = builtins.readFile ./skel/niri/src/spawn.kdl;

    # Umbriel and Noctalia configs are now deployed via global defaults
    # Users can override with ~/.config/{umbriel,noctalia}/{config-name}.toml
    # See modules/umbriel-defaults.nix and modules/noctalia-defaults.nix

    # Other configuration files
    "skel/.config/baloofilerc".text = builtins.readFile ./skel/baloofilerc;
    "skel/.config/gtk-3.0/bookmarks".text = builtins.readFile ./skel/gtk-3.0/bookmarks;
    "skel/.config/gtk-3.0/gtk.css".text = builtins.readFile ./skel/gtk-3.0/gtk.css;
    "skel/.config/gtk-3.0/noctalia.css".text = builtins.readFile ./skel/gtk-3.0/noctalia.css;
    "skel/.config/gtk-3.0/settings.ini".text = builtins.readFile ./skel/gtk-3.0/settings.ini;
  };
}