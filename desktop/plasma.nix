{ config, pkgs, ... }:

{
  # Enable X11 (Plasma still depends on it for now in many setups)
  services.xserver.enable = true;

  # KDE Plasma 6
 
  services.desktopManager.plasma6.enable = true;

  # Plasma and niri both mkDefault this option; greetd launches
  # "Plasma (Wayland)" anyway, so force plasma to resolve the conflict.
  services.displayManager.defaultSession = pkgs.lib.mkForce "plasma";
  
  # Keyboard
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

}

