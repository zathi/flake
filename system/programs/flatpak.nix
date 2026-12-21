{ inputs, ... }:
{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

  services.flatpak = {
    enable = true;
    packages = [ "com.spotify.Client" ]; # o sober (roblox) está em system/games/sober.nix
    uninstallUnmanaged = false; # não remove flatpaks instalados à mão
  };
}
