# Gerenciador de arquivos: o Luciole (do projeto Noctalia), também usado nas janelas de "abrir/salvar arquivo"
{ lib, pkgs, ... }:
{
  environment.systemPackages = [ pkgs.luciole ];
  programs.niri.useNautilus = false; # o módulo do niri registra o nautilus no dbus para o portal do gnome; agora quem faz isso é o luciole

  xdg.portal = {
    extraPortals = [ pkgs.luciole ]; # registra o portal dele e o serviço "mostrar na pasta" (FileManager1) no dbus
    config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce "luciole"; # no lugar do portal do gnome, que precisa do nautilus
  };
}
