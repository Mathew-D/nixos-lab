{ pkgs, ... }:

{
  # Deploy global default noctalia configuration to /etc/xdg/noctalia/
  environment.etc."xdg/noctalia/noctalia-config.toml" = {
    text = builtins.readFile ./skel/noctalia/noctalia-config.toml;
  };
}

