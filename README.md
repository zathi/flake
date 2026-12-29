# flake

My NixOS config for my desktop (`pole`) and laptop (`nixos`), sharing one setup built on niri, home-manager and import-tree.

Still putting it together, so it changes a lot.

## Layout

```
flake.nix   inputs, and the outputs: hosts, the overlay with my own packages, the formatter
hosts/      one folder per machine, plus default.nix, which builds each one
  desktop/     nvidia, games ssd, usb hub, secure boot + windows entry; steam.nix (steam, millennium); wheel.nix (g29)
  laptop/      hostname and scheduler mode
system/     NixOS, shared by both machines, one file per subject
  boot.nix       limine, kernel, cpu scheduler, zram
  nix.nix        nix settings, the overlay, nh, nix-ld
  user.nix       the user, shell, locale, and home-manager (which loads home/)
  network.nix    networkmanager, ssh, tailscale, tcp
  hardware.nix   bluetooth, power, disks and usb drives, keyboard
  desktop.nix    niri, umbriel, login screen, pole, luciole, flatpak
  games.nix      gamemode, gamescope, sober (roblox)
home/       home-manager, shared by both machines
  desktop/     niri, umbriel, noctalia, theme (livery, gtk, qt, fonts, cursor), essentials (media, archives, usb automount, default apps)
  apps/        GUI apps: browsers, vesktop, openwhispr (dictation), ghostty, zed, wine sandbox, proton (pass and vpn, app and cli; drive, cli only), games (prism launcher, roblox studio), and the one-liners in misc.nix
  cli/         shell (fish, starship), tools (git, ssh, terminal programs), dev (neovim, rust, AI agents), fastfetch, vms
pkgs/       packages that aren't in nixpkgs or any flake, built here (exe-sandbox)
assets/     non-nix files (livery mark for fastfetch)
```

`system/` and `home/` are loaded whole by import-tree: any `.nix` dropped there is picked up
(files starting with `_` are skipped, they're meant to be imported by another file).
`hosts/<name>/` is imported only by its own machine.

## Where to put things

| I want to... | Goes in |
|---|---|
| install a program from nixpkgs (no config) | `home.packages` in the matching file of `home/` (`cli/tools.nix`, `apps/misc.nix`...) |
| configure a program that has a home-manager module | `programs.<name>` in its own file in `home/apps/` or `home/cli/` |
| something that needs root (service, driver, udev rule, firewall) | the matching file of `system/` |
| something only one machine has | `hosts/<machine>/` |
| a flatpak | `services.flatpak.packages` in `system/desktop.nix` |
| a program that's not in nixpkgs (and no flake packages it) | a file in `pkgs/`, one line in `pkgs/default.nix`, then use `pkgs.<name>` anywhere |
| a program a flake provides | an input in `flake.nix`, then `inputs.<name>.packages.${system}.default` |

Search packages and options with `nix-search-tv` (or search.nixos.org). After any change: `nrs`.
A program in `pkgs/` can be built on its own with `nix build .#<name>`.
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
- `fc` commits everything as "flake commit" and pushes to GitHub
- `nfu` updates every input, `nfur` updates and rebuilds

Only the last 5 generations are kept: older ones are dropped on every switch, and nh clears the store daily.

## Desktop shell

[Pole](https://github.com/zathi/pole), my own Quickshell shell for niri, comes in as the `pole` flake input
(the tarball of the branch set in `flake.nix`) and starts with the niri session. It replaced Pulsar.
It's the launcher (`Mod+Space`), wallpaper and notifications. After pushing to Pole: `nix flake update pole`.

[Umbriel](https://github.com/noctalia-dev/umbriel) is a second session to pick on the login screen, with the niri config translated in
`home/desktop/umbriel.nix`. Its shell is [Noctalia](https://github.com/noctalia-dev/noctalia) (`home/desktop/noctalia.nix`), since Pole only talks to niri.

## Dictation

[OpenWhispr](https://github.com/OpenWhispr/openwhispr) starts hidden with the session. `Mod+D` starts and stops dictation
(the text is pasted where the cursor is), `Mod+Shift+D` cancels. The local models (Whisper Turbo, Ribbon 1 and Text Edit 2B)
are downloaded by the flake; which one is used, the language and the microphone are picked inside the app.
Update with `nix flake update openwhispr`.

## Theme

Everything follows [Livery](https://github.com/zathi/livery-theme) through its home-manager module, set up in
`home/desktop/theme.nix`: GTK 3/4 and libadwaita, Qt (through the GTK colors), Ghostty, Luciole, Zed, Vesktop, btop, fzf and Steam (Millennium, desktop only).
Change `livery.variant` in that file (dark, light, high-contrast, night, oled) to switch all of them at once.
niri takes the Livery dark colors in `home/desktop/niri.nix`. fish and starship use the terminal's colors by name, so they follow Ghostty.
Icons are Livery's own, falling back to Adwaita.

## Remote access

SSH only takes keys (listed in `system/user.nix`). Tailscale connects the machines from anywhere:
after `sudo tailscale up` on both, `ssh desktop` and `ssh laptop` reach each other on the same network or away.
