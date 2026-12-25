{ pkgs, ... }:
let
  # converte imagens em arte ascii (github.com/drbsy/image2ascii); não está no nixpkgs
  image2ascii = pkgs.stdenv.mkDerivation {
    pname = "image2ascii";
    version = "0-unstable-2026-12-24";
    src = pkgs.fetchFromGitHub {
      owner = "drbsy";
      repo = "image2ascii";
      rev = "741195524cbc69f24851c9bfd451c495e9f45871";
      hash = "sha256-wgfJxOCeBPHx2DgHAnTzitzrkAlNsMsaS4UstJj2ZTc=";
    };
    makeFlags = [ "CC=${pkgs.stdenv.cc.targetPrefix}cc" ];
    installPhase = "install -Dm755 image2ascii -t $out/bin"; # o Makefile não tem install
    meta.mainProgram = "image2ascii";
  };
in
{
  home.packages = [ image2ascii ];
}
