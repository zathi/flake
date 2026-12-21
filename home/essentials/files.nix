{ pkgs, ... }:
{
  home.packages = with pkgs; [
    zip
    unzip
    unrar
    tree
  ];

  # pendrives e discos novos montam sozinhos em /run/media/mad (precisa do udisks2, em system/hardware/disks.nix)
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true; # avisa ao montar/desmontar (notificação da pulsar)
    tray = "never"; # sem ícone na bandeja
  };

  xdg.mimeApps.enable = true; # apps padrão: o home-manager gera o mimeapps.list, cada módulo adiciona os seus
  xdg.mimeApps.defaultApplications."inode/directory" = [ "dev.noctalia.luciole.desktop" ]; # pastas abrem no luciole (system/desktop/luciole.nix)
}
