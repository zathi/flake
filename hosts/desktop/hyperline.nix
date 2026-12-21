# Hyperline (hyperline.gg, lobbies e mods do Deadlock): só no desktop, precisa da Steam
# O binário se instala sozinho em ~/.local/share e se atualiza sozinho, então fica fora do flake;
# aqui o nix-ld só dá as libs que ele linka (lista do install.sh do tarball)
{ pkgs, ... }:
{
  programs.nix-ld.libraries = with pkgs; [
    libglvnd # libEGL
    wayland
    libxkbcommon
    libx11
    libxcursor
    libxfixes
    libxrender
    libxcb
  ];
}
