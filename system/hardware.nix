# Hardware comum aos dois: bluetooth, energia, discos e pendrives, teclado
{ pkgs, ... }:
{
  hardware.bluetooth.enable = true;
  services.blueman.enable = true; # blueman-manager para parear dispositivos

  services.power-profiles-daemon.enable = true; # perfis economia/equilibrado/desempenho
  services.upower.enable = true; # informações de bateria e energia para os apps

  services.udisks2.enable = true; # detecta e monta discos sem root (pendrives, hds externos)
  services.gvfs.enable = true; # lixeira, celulares (mtp) e discos no gerenciador de arquivos

  fileSystems."/".options = [ "noatime" ]; # raiz de cada host: não grava a hora de cada leitura (menos escrita no ssd)

  boot.supportedFilesystems = [
    "ntfs" # discos do windows
    "exfat" # pendrives e cartões sd
  ];

  # escalonador de disco por tipo: nvme sem fila extra, ssd sata mq-deadline, hd bfq
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="nvme[0-9]*n[0-9]*", ATTR{queue/scheduler}="none"
    ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
    ACTION=="add|change", KERNEL=="sd[a-z]*", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
  '';

  # teclado com vendor 3151 (usb e bluetooth): libera o hidraw para o usuário logado,
  # para o configurador web/app (e o via-tui) conseguir falar com ele sem root.
  # Vai num arquivo 70-*.rules e não em extraRules: extraRules vira 99-local.rules,
  # que roda depois do 73-seat-late.rules, e aí o TAG+="uaccess" chega tarde demais.
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/70-epomaker-keyboard.rules" ''
      KERNEL=="hidraw*", ATTRS{idVendor}=="3151", MODE="0660", TAG+="uaccess"
      KERNEL=="hidraw*", KERNELS=="0005:3151:*", MODE="0660", TAG+="uaccess"
    '')
  ];
}
