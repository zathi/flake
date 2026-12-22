# flake

My NixOS config for my desktop (`pole`) and laptop (`nixos`), sharing one setup built on niri, home-manager and import-tree.

Still putting it together, so it changes a lot.

## Layout

```
hosts/      per-machine stuff (desktop: nvidia, games ssd, steam + millennium, g29 wheel; laptop)
system/     NixOS: boot, user, locale, network (ssh, tailscale, tcp), nix, hardware (disks), niri, login, pulsar, luciole (file manager), flatpak, games (gamemode, gamescope, sober flatpak)
home/       home-manager
  desktop/     niri, gtk, fonts and cursor
  essentials/  the basics: media viewers, archives, automounting usb drives
  apps/        GUI apps (zen, zed, ghostty, vesktop, sandboxed wine for .exe, ...)
  shell/       fish and starship
  cli/         git, ssh, vms (vm-curator) and terminal packages
  dev/         rust, claude code, opencode
  games/       sober (roblox), prism launcher (minecraft)
assets/     non-nix files (livery mark for fastfetch)
```

Any `.nix` file dropped into those folders gets picked up by import-tree.
Files starting with `_` are skipped, they're meant to be imported by another file.

## Hosts

| Machine | Folder | Config name (= hostname) |
|---|---|---|
| desktop | `hosts/desktop` | `pole` |
| laptop | `hosts/laptop` | `nixos` |

The config name, not the folder, is what goes after `#`. It must match the machine's
`networking.hostName`, so `nh os switch` finds it on its own.
The user (`mad`) is set in `hosts/default.nix`.

## Usage

```sh
git clone https://github.com/zathi/flake.git ~/flake
sudo nixos-rebuild switch --flake ~/flake#pole
```

Swap `hosts/desktop/hardware-configuration.nix` for your own first.

On the laptop, generate its hardware config, stage it (flakes only see files git knows about) and build `#nixos`:

```sh
nixos-generate-config --show-hardware-config > ~/flake/hosts/laptop/hardware-configuration.nix
git -C ~/flake add -A
sudo nixos-rebuild switch --flake ~/flake#nixos
```

A host only shows up in the flake once its folder has a `hardware-configuration.nix`.
To add another one, create `hosts/<name>/` and add it to the list in `hosts/default.nix`
(the name must match its `networking.hostName`).

After the first build:

- `nrs` stages everything and rebuilds (`git add .` + `nh os switch`)
- `fc [message]` commits and pushes to GitHub (defaults to "flake commit")

Only the last 5 generations are kept: older ones are dropped on every switch, and nh clears the store daily.

## Desktop shell

Pulsar, my own Quickshell shell, comes in as the `pulsar` flake input (a local clone in
`~/Projects/discontinued/shell-antiga`, since its GitHub repo is gone) and starts with the niri session.
It's the launcher (`Mod+Space`), wallpaper picker, notifications and polkit agent.
After committing changes in the clone: `nix flake update pulsar`.

## Theme

Everything follows [Livery](https://github.com/zathi/livery-theme) through its home-manager module, set up in
`home/desktop/theme.nix`: GTK 3/4 and libadwaita, Qt (through the GTK colors), Ghostty, Luciole, Zed, Vesktop, btop, fzf and Steam (Millennium, desktop only).
Change `livery.variant` in that file (dark, light, high-contrast, night, oled) to switch all of them at once.
niri takes the Livery dark colors in `home/desktop/niri.nix`. fish and starship use the terminal's colors by name, so they follow Ghostty.
Icons are Adwaita (Livery has no icon theme). The wallpaper colors Pulsar generates with [matugen](https://github.com/InioX/matugen) are not used.

## Remote access

SSH only takes keys (listed in `system/core/users.nix`). Tailscale connects the machines from anywhere:
after `sudo tailscale up` on both, `ssh desktop` and `ssh laptop` reach each other on the same network or away.
