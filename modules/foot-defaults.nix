
{ pkgs, ... }:
let
footWithOptionalInclude = pkgs.foot.overrideAttrs (oldAttrs: {
  postPatch = (oldAttrs.postPatch or "") + ''
    substituteInPlace config.c \
      --replace-fail \
        'LOG_CONTEXTUAL_ERRNO("failed to open");' \
        'if (errno == ENOENT) { free(_include_path); return true; } LOG_CONTEXTUAL_ERRNO("failed to open");'
  '';
});
in
{
  environment.systemPackages = [ footWithOptionalInclude ];

  # Deploy global default Foot configuration to /etc/xdg/foot/
  environment.etc."xdg/foot/foot.ini".text = ''
    term=foot
    #term=foot
    # rename to foot.ini and add your custom foot overrides hereafter
    #term=foot-extra
    resize-delay-ms=50
    font=RobotoMono Nerd Font Mono:size=12
    selection-target=clipboard
    #initial-window-size-pixels=2000x1000
    #dpi-aware=yes

    [main]
    include=~/.config/foot/themes/noctalia
    shell=/run/current-system/sw/bin/fish
    # pad=WIDTHxHEIGHT
    # Adds at least WIDTH pixels left/right
    # and HEIGHT pixels top/bottom inside the terminal
    pad=10x20

    [csd]
    preferred=none
    size=24

    [scrollback]
    lines=10000

    [cursor]
    # style=block
    #color=141a1b eeeeee

    [colors-light]
    foreground=e0e2e8
    background=101418
    selection-foreground=e0e2e8
    selection-background=0f4a73
    cursor=101418 9ccbfb

    regular0=101418
    regular1=ff729c
    regular2=7dfb8e
    regular3=fff772
    regular4=82b7ee
    regular5=234b74
    regular6=9ccbfb
    regular7=eff7ff
    bright0=969ca3
    bright1=ff9fbc
    bright2=a5ffb1
    bright3=fffaa5
    bright4=acd5ff
    bright5=bbdcff
    bright6=d3e9ff
    bright7=f8fbff

    dim-blend-towards=black

    [colors-dark]
    alpha=0.9
    foreground=f2f4f8
    background=161616
    regular0=262626
    regular1=ee5396
    regular2=42be65
    regular3=82cfff
    regular4=33b1ff
    regular5=ff7eb6
    regular6=3ddbd9
    regular7=dde1e6
    bright0=393939
    bright1=ee5396
    bright2=42be65
    bright3=82cfff
    bright4=33b1ff
    bright5=ff7eb6
    bright6=3ddbd9
    bright7=ffffff
    selection-foreground=161616
    selection-background=f2f4f8
    cursor=161616 f2f4f8

    [mouse-bindings]
    #select-extend=none
    #select-word=none
    #select-begin=none
    primary-paste=none
    select-begin-block=none
    select-extend-character-wise=none
    clipboard-copy=Control+BTN_LEFT
    clipboard-paste=Control+BTN_RIGHT

    [key-bindings]
    clipboard-copy=Control+Shift+c
    clipboard-paste=Control+Shift+v
  '';
}
