# Global Configuration System for Umbriel & Noctalia

## Overview

This NixOS lab deployment now includes **global default configurations** for both Umbriel (window manager) and Noctalia (shell environment). These defaults are deployed system-wide to `/etc/` and users can customize them without modifying the repository.

## How It Works

### Configuration Priority

The applications use configurations in this order:

1. **User override** (if exists) → `~/.config/{app}/{config-file}`
   - `umbriel`: `~/.config/umbriel/umbriel.toml`
   - `noctalia`: `~/.config/noctalia/noctalia-config.toml`

2. **System default** → `/etc/{app}/default.toml`
   - Deployed via NixOS modules during system rebuild
   - Version-controlled in this repository

## For Users

### Using the Default Configuration

After system rebuild, the global defaults are automatically available at:
- `/etc/umbriel/default.toml`
- `/etc/noctalia/default.toml`

The applications will use these automatically if no user config exists.

### Customizing Your Settings

To customize for your user without affecting others:

**For Umbriel:**
```bash
mkdir -p ~/.config/umbriel
cp /etc/umbriel/default.toml ~/.config/umbriel/umbriel.toml
# Edit your config
nano ~/.config/umbriel/umbriel.toml
```

**For Noctalia:**
```bash
mkdir -p ~/.config/noctalia
cp /etc/noctalia/default.toml ~/.config/noctalia/noctalia-config.toml
# Edit your config
nano ~/.config/noctalia/noctalia-config.toml
```

Once your custom config exists, it will override the global defaults.

### Resetting to Defaults

To reset to the global defaults, simply remove your user config:

```bash
rm ~/.config/umbriel/umbriel.toml
# or
rm ~/.config/noctalia/noctalia-config.toml
```

Then restart the application or log out and back in.

## For System Administrators

### Modifying Global Defaults

The global default configurations are defined in NixOS modules:

- [`modules/umbriel-defaults.nix`](/home/mdusome/nixos-lab/modules/umbriel-defaults.nix)
- [`modules/noctalia-defaults.nix`](/home/mdusome/nixos-lab/modules/noctalia-defaults.nix)

To change the system-wide defaults:

1. Edit the appropriate module file
2. Modify the configuration section between the triple quotes
3. Commit changes to git
4. Rebuild all systems: `./rebuild-labs.sh`

**Example:** Changing umbriel's default accent color

Edit `modules/umbriel-defaults.nix`, find the `[colors]` section:
```toml
[colors]
accent_primary = "#9CCFD8FF"  # Change this value
```

After rebuild, all systems will use the new default (unless users have their own overrides).

### Enabling/Disabling Modules

Both modules are imported in [`base.nix`](/home/mdusome/nixos-lab/base.nix):

```nix
./modules/umbriel-defaults.nix
./modules/noctalia-defaults.nix
```

To disable a module for specific hosts, remove the import from that host's configuration.

## Default Settings

### Umbriel

**Theme:** Rose Pine (custom)
- Background: `#16161D`
- Accent: `#9CCFD8` (cyan)
- Error: `#EB6F92` (rose)

**Layout:** Scrolling mode
- Gap: 16px
- Extent presets: 33%, 50%, 67%

**Input**
- Keyboard: US layout
- Mouse: Flat accel profile

**Keybinds**
- Mod key: Super
- Navigation: `Mod+HJKL` (vim-style)
- Launcher: `Mod+D`
- Terminal: `Mod+Return` or `Mod+T`
- Autostart: Noctalia shell

### Noctalia

**Theme:** Noctalia (community)
**Bar:** Main taskbar enabled
- Position: Bottom of primary display
- Scale: 1.2x
- Widgets: Launcher, taskbar, media, system stats, network, clock, control center

**Wallpaper**
- Directory: `/home/mdusome/images`
- Auto-rotation: Random order

**Idle Behavior**
- Lock screen: 10 minutes
- Screen off: 11 minutes

**Weather** enabled in Bowmanville, Canada

**Screenshots** use `satty` for annotation

## Troubleshooting

**Q: I modified the global default config but my changes aren't applied**
A: Check if you have a user config at `~/.config/{app}/{config-name}.toml`. User configs take precedence. Remove it to use the global defaults.

**Q: The system default file doesn't exist**
A: This means NixOS modules aren't being imported. Check:
1. `base.nix` includes the modules
2. Your host configuration imports `base.nix`
3. Run `sudo nixos-rebuild switch` to apply the modules

**Q: I want to use different defaults for different hosts**
A: Create a host-specific module that imports and extends the base module, or override specific values in that host's configuration.

## Files

- **NixOS Modules:**
  - [`modules/umbriel-defaults.nix`](/home/mdusome/nixos-lab/modules/umbriel-defaults.nix) - System default umbriel config
  - [`modules/noctalia-defaults.nix`](/home/mdusome/nixos-lab/modules/noctalia-defaults.nix) - System default noctalia config

- **Configuration:**
  - [`base.nix`](/home/mdusome/nixos-lab/base.nix) - Main system configuration that imports the modules

- **User configs (not in repo):**
  - `~/.config/umbriel/umbriel.toml` - User-specific umbriel overrides
  - `~/.config/noctalia/noctalia-config.toml` - User-specific noctalia overrides

## See Also

- [Umbriel Documentation](https://github.com/noctalia-dev/umbriel)
- [Noctalia Documentation](https://github.com/noctalia-dev/noctalia)
