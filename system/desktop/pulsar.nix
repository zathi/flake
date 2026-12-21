{ inputs, pkgs, ... }:
{
  imports = [ inputs.pulsar.nixosModules.default ];

  programs.pulsar.enable = true; # minha shell: launcher, wallpaper, notificações e polkit (inicia com a sessão do niri)

  environment.systemPackages = [ pkgs.quickshell ]; # `qs` para mexer na shell a partir do clone em ~/Projects/discontinued/shell-antiga
}
