{ config, pkgs, ... }: {
  imports = [
    ../../base.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "lab01";
  networking.domain = "bhs.local";

  # Binary cache for the rest of the lab fleet.
  # Secret key lives at /var/lib/nix-serve/key.secret on lab01 only
  # (generated once with nix-store --generate-binary-cache-key).
  services.nix-serve = {
    enable = true;
    package = pkgs.nix-serve-ng; # perl nix-serve is broken on 26.11 (missing Nix::Config)
    port = 5000;
    openFirewall = true;
    secretKeyFile = "/var/lib/nix-serve/key.secret";
  };
}
