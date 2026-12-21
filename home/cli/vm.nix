# Máquinas virtuais com o vm-curator (TUI sobre o qemu, sem libvirt): VMs ficam em ~/vm-space
{ pkgs, lib, ... }:
let
  enable = true; # false para desligar tudo deste arquivo
in
lib.mkIf enable {
  home.packages = with pkgs; [
    vm-curator
    qemu # o vm-curator chama qemu-system-* e qemu-img; já vem com o firmware uefi (edk2)
    swtpm # tpm virtual, exigido pelo windows 11
    virt-viewer # tela "spice-app": área de transferência compartilhada com a vm
  ];

  xdg.desktopEntries.vm-curator = {
    name = "VM Curator";
    comment = "Máquinas virtuais";
    exec = "ghostty -e vm-curator"; # é um app de terminal: abre numa janela do ghostty
    icon = "computer";
    categories = [
      "System"
      "Emulator"
    ];
  };
}
