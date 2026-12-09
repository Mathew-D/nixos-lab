{ config, pkgs, ... }: {
  imports = [
    ../../base.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "lab01";
  networking.domain = "bhs.local";

  # Binary cache for the rest of the lab fleet.
  # harmonia is multi-threaded (nix-serve-ng is single-threaded and was
  # the bottleneck during fleet rebuilds). Secret key lives at
  # /var/lib/nix-serve/key.secret on lab01 only (generated once with
  # nix-store --generate-binary-cache-key); signatures stay
  # "lab01-cache:" so no client trusted-keys changes are needed.
  services.harmonia.cache = {
    enable = true;
    signKeyPaths = [ "/var/lib/nix-serve/key.secret" ];
  };
  networking.firewall.allowedTCPPorts = [ 5000 ];
}
