# Pacotes que não existem no nixpkgs, feitos aqui. Entram no `pkgs` de todo o flake pelo overlay
# (system/nix.nix), então os módulos usam `pkgs.exe-sandbox` como qualquer outro pacote.
final: _prev: {
  exe-sandbox = final.callPackage ./exe-sandbox.nix { };
  herdr-app = final.callPackage ./herdr-app.nix { };
}
