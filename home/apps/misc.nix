# Apps que são só uma linha; um app que ganhar configuração vai para um arquivo próprio
{ pkgs, ... }:
{
  home.packages = [ pkgs.obs-studio ];

  programs.zapzap.enable = true; # whatsapp web como app
}
