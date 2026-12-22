{ inputs, ... }:
{
  imports = [ inputs.pole.nixosModules.default ];

  programs.pole = {
    enable = true; # minha shell (github.com/zathi/pole): launcher, wallpaper, notificações, ilha e pílulas
    autostart = true; # pole.service inicia com a sessão do niri
  };
}
