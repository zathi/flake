# Cada host = a pasta dele em hosts/ + tudo de system/ (que, pelo system/user.nix, carrega home/).
# O nome à esquerda tem que ser igual ao networking.hostName do host,
# assim `nh os switch` e `nixos-rebuild switch --flake ~/flake` acham sozinhos.
{ self, inputs, ... }:
let
  inherit (inputs.nixpkgs) lib;
  username = "mad";

  hosts = {
    pole = ./desktop;
    nixos = ./laptop;
  };

  mkHost =
    dir:
    lib.nixosSystem {
      specialArgs = { inherit self inputs username; };
      modules = [
        dir
        (inputs.import-tree ../system) # todo .nix de system/ (os que começam com "_" ficam de fora)
      ];
    };

  installed = lib.filterAttrs (
    _: dir: builtins.pathExists (dir + "/hardware-configuration.nix")
  ) hosts; # host sem hardware-configuration.nix ainda não existe
in
builtins.mapAttrs (_: mkHost) installed
