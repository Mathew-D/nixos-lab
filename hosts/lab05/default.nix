{ config, pkgs, ... }: {
  imports = [
    ../../base.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "lab05";
  networking.domain = "bhs.local";

  # Second binary cache for the fleet (shares lab01's signing key, so
  # narinfo signatures stay "lab01-cache:" and no trusted-key changes
  # are needed fleet-wide). On a different switch than lab01 so the two
  # caches don't share an uplink. Serves whatever its store already has;
  # clients fall back to lab01 for paths it lacks.
  services.harmonia.cache = {
    enable = true;
    signKeyPaths = [ "/var/lib/nix-serve/key.secret" ];
  };
  networking.firewall.allowedTCPPorts = [ 5000 ];
}
