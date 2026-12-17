{ config, pkgs, inputs, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      euro-office-desktopeditors = inputs.euro-office.packages.${prev.stdenv.hostPlatform.system}.default;
      # nixpkgs#593403: autoPatchelfHook rewrites Copilot's static-PIE
      # tgrep binaries and they segfault on launch. postFixup runs BEFORE
      # autoPatchelfPostFixup, so the restore must happen in installCheck
      # (a no-op for this Makefile-less package) to run truly last. The
      # build tree shares inodes with $out (cp -r preserves hardlinks), so
      # restore pristine bytes from the source tarball instead.
      vscode = prev.vscode.overrideAttrs (old: {
        doInstallCheck = true;
        postInstallCheck = ''
          tmp=$(mktemp -d)
          trap 'rm -rf "$tmp"' EXIT
          tar -xzf "$src" -C "$tmp" \
            "VSCode-linux-x64/resources/app/node_modules.asar.unpacked/@microsoft/copilot-sdk-linux-x64/tgrep/bin/linux-x64/tgrep" \
            "VSCode-linux-x64/resources/app/extensions/copilot/node_modules/@github/copilot/sdk/tgrep/bin/linux-x64/tgrep" \
            "VSCode-linux-x64/resources/app/extensions/copilot/node_modules/@github/copilot/tgrep/bin/linux-x64/tgrep"
          install -m 755 \
            "$tmp/VSCode-linux-x64/resources/app/node_modules.asar.unpacked/@microsoft/copilot-sdk-linux-x64/tgrep/bin/linux-x64/tgrep" \
            "$out/lib/vscode/resources/app/node_modules/@microsoft/copilot-sdk-linux-x64/tgrep/bin/linux-x64/tgrep"
          install -m 755 \
            "$tmp/VSCode-linux-x64/resources/app/extensions/copilot/node_modules/@github/copilot/sdk/tgrep/bin/linux-x64/tgrep" \
            "$out/lib/vscode/resources/app/extensions/copilot/node_modules/@github/copilot/sdk/tgrep/bin/linux-x64/tgrep"
          install -m 755 \
            "$tmp/VSCode-linux-x64/resources/app/extensions/copilot/node_modules/@github/copilot/tgrep/bin/linux-x64/tgrep" \
            "$out/lib/vscode/resources/app/extensions/copilot/node_modules/@github/copilot/tgrep/bin/linux-x64/tgrep"
        '';
      });
    })
  ];

  imports = [
   ./modules/freeipa-accountsservice.nix
   ./display/greetd.nix
    ./desktop/niri.nix
    ./desktop/plasma.nix
    ./desktop/umbriel.nix
    ./users
    ./modules/cli.nix
    ./modules/apps.nix
    ./modules/shell.nix
    ./modules/env.nix
    ./modules/skel.nix
    ./modules/theme.nix
    ./modules/design-tech.nix
    ./modules/umbriel-defaults.nix
    ./modules/noctalia-defaults.nix
    ./modules/foot-defaults.nix
  ];

# Turn flakes on and trust Noctalia cache
 nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Split fleet fetches across the two lab caches: even-numbered labs
    # prefer lab05 (the second cache), everyone else prefers lab01.
    # Nix falls back to the other cache for paths a server lacks.
    substituters =
      (if builtins.elem config.networking.hostName [
        "lab02" "lab06" "lab08" "lab10" "lab12" "lab14" "lab16" "lab18"
        "lab20" "lab22" "lab24" "lab26" "lab28" "lab30" "lab32"
      ] then [
        "http://lab05.bhs.local:5000"
        "http://lab01.bhs.local:5000"
      ] else [
        "http://lab01.bhs.local:5000"
        "http://lab05.bhs.local:5000"
      ]) ++ [
        "https://cache.nixos.org/"
        "https://noctalia.cachix.org"
        "https://umbriel.cachix.org"
      ];
    trusted-users = [ "root" "@wheel" "mdusome" ];
    trusted-public-keys = [
      "lab01-cache:sMnETeA05x8W5s5BrkdLiIG+6Npk5CodIy84sOOK/LE="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.memtest86.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Latest kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  #Networking
  networking.networkmanager.enable = true;
  networking.networkmanager.dns = "none";
  networking.networkmanager.settings.main = {
    "rc-manager" = "unmanaged";
  };
   networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 22 ];

    extraCommands = ''
      iptables -A nixos-fw -p tcp --source 172.22.14.0/24 --dport 5990:8000 -j nixos-fw-accept
    '';

    extraStopCommands = ''
      iptables -D nixos-fw -p tcp --source 172.22.14.0/24 --dport 5990:8000 -j nixos-fw-accept || true
    '';
  };

 
  networking.resolvconf.enable = false;
  networking.nameservers = [ "172.22.14.10" ];
  environment.etc."resolv.conf".text = ''
    nameserver 172.22.14.10
  '';
 # networking.firewall.enable = true;
  services.gvfs = {
  enable = true;
  package = pkgs.gnome.gvfs;
};
  #freeipa
  security.ipa = {
    enable = true;
    domain = "bhs.local";
    realm = "BHS.LOCAL";
    server = "ipa.bhs.local";
    basedn = "dc=bhs,dc=local";
    certificate = pkgs.fetchurl {
      url = "http://ipa.bhs.local/ipa/config/ca.crt";
      hash = "sha256-SbbcHlTiJPk8+x6kjIBOWsWMaTBk9dVsCjRgyw0LIdE=";
    };
  };

  # IPA sudo: serve sudo rules from FreeIPA via SSSD's sudo responder.
  # "files" stays first in nsswitch so local /etc/sudoers still applies;
  # IPA sudo commands/roles (e.g. allow_sysadmins) resolve via "sss".
  # sudo's sss backend is opt-in: without withSssd it ignores "sss".
  security.sudo.package = pkgs.sudo.override { withSssd = true; };
  services.sssd.settings."domain/bhs.local".sudo_provider = "ipa";
  system.nssDatabases.sudoers = [ "sss" ];

services.accounts-daemon.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
    };
  };

  security.sudo = {
    enable = true;
    wheelNeedsPassword = true;
    extraRules = [
      {
        users = [ "mdusome" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;


  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # Fonts
fonts.packages = with pkgs; [
  noto-fonts
  noto-fonts-cjk-sans
  noto-fonts-color-emoji
  nerd-fonts.roboto-mono
];  

  # Weekly GC: prune the system profile to the current + previous
  # generation, then collect unreachable store paths. nix.gc.automatic
  # only supports --delete-older-than (time-based) or --delete-old
  # (current only); this keeps exactly one rollback generation.
  systemd.services.nix-gc-keep2 = {
    description = "Nix GC: keep current + previous generation";
    serviceConfig.Type = "oneshot";
    after = [ "nix-daemon.service" ];
    script = ''
      set -euo pipefail
      PROFILE=/nix/var/nix/profiles/system
      mapfile -t gens < <(${pkgs.nix}/bin/nix-env --profile "$PROFILE" --list-generations \
        | ${pkgs.gawk}/bin/awk 'NR>1 {print $1}' | sort -n)
      extra=$((''${#gens[@]} - 2))
      if ((''${#gens[@]} == 0)); then
        echo "no generations found for $PROFILE" >&2
        exit 1
      fi
      if (( extra > 0 )); then
        ${pkgs.nix}/bin/nix-env --profile "$PROFILE" \
          --delete-generations ''${gens[@]:0:extra}
      fi
      exec ${config.nix.package}/bin/nix-collect-garbage
    '';
  };
  systemd.timers.nix-gc-keep2 = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  time.timeZone = "America/Toronto";
  i18n.defaultLocale = "en_CA.UTF-8";

  #Hardware
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true; 
  hardware.amdgpu.opencl.enable = true;

  boot.supportedFilesystems = [ "cifs" ];

  environment.systemPackages = with pkgs; [
    cifs-utils
  ];

  systemd.tmpfiles.rules = [
    "d /mnt/teacher 0777 root root - -"
  ];

  fileSystems."/mnt/teacher" = {
    device = "//teacher.bhs.local/teacher";
    fsType = "cifs";
    options = [
      "guest"
      "nofail"
      "_netdev"
      "x-systemd.automount"
      "x-systemd.idle-timeout=600"
      "vers=3.0"
      "iocharset=utf8"
      "dir_mode=0777"
      "file_mode=0666"
    ];
  };

  # Printing
  services.printing.enable = true;
  services.printing.drivers = with pkgs; [
    gutenprint
    hplipWithPlugin
  ];
  services.printing.browsing = true;
  services.printing.openFirewall = true;
  services.ipp-usb.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  hardware.printers.ensurePrinters = [
    {
      name = "Dell-C2660dn";
      description = "Dell C2660dn color laser";
      deviceUri = "ipp://172.22.14.24/ipp";
      model = "everywhere";
    }
  ];

  # Audio (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  
  programs.nix-ld.enable = true;

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.05";
}

