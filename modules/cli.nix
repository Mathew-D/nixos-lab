{ pkgs, inputs, ... }:

let
  rust-bin = inputs.rust-overlay.lib.mkRustBin { } pkgs;
  rustToolchain = rust-bin.fromRustupToolchain {
    channel = "stable";
    components = [
      "rustfmt"
      "clippy"
      "rust-analyzer"
      "rust-src"
    ];
    targets = [
      "x86_64-unknown-linux-gnu"
      "wasm32-unknown-unknown"
    ];
  };
in
{
  environment.systemPackages = with pkgs; [
    # Core
    curl
    wget
    git
    file
    unzip
    zip
    killall
    procps
    cloudflared
    #login to freeipa
    freeipa
    
    # Modern CLI tools
    fd
    ripgrep
    bat
    eza
    fzf

    # Utilities
    ps_mem
    tree
    btop
    wl-clipboard
    wayland-utils
    brightnessctl
    xwayland-satellite # xwayland support
    playerctl
    wireguard-tools
    pciutils
    gpu-screen-recorder
    #sssd
    zenity
    #Dev Tools
    jdk25
    openjfx
    libXtst
    glib
    gtk3
    corefonts

    mesa
    libglvnd
    vulkan-loader
    vulkan-tools
    mesa-demos

    (python314.withPackages (ps: with ps; [
      pyside6
      pygame
    ]))

    qt6Packages.qttools
    #qt6.qttools
    #qt6.base
    
    libX11
    libXcursor
    libXi
    libXrandr
    libXinerama
    libxkbcommon
    libXxf86vm
    gcc
    rustToolchain
  ];


  
}
