# Boot (limine + secure boot), kernel, escalonador de cpu e memória
{ lib, pkgs, ... }:
{
  boot.loader = {
    systemd-boot.enable = false;
    efi.canTouchEfiVariables = true;
    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 5; # a /boot tem só 200 MB (dividida com o windows): só as 5 últimas gerações
    };
  };

  environment.systemPackages = with pkgs; [
    sbctl # chaves do secure boot
    efibootmgr # ver e editar as entradas de boot da uefi
  ];

  boot.kernelPackages = pkgs.linuxPackages_zen; # kernel ajustado para desktop e jogos (menos latência)

  services.scx-loader = {
    # escalonador de cpu (sched_ext)
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = lib.mkDefault "Gaming"; # focado em jogos; o notebook usa Auto (hosts/laptop)
    };
  };

  zramSwap = {
    # swap comprimido na ram: evita travadas quando a memória enche (não havia swap)
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  boot.kernel.sysctl = {
    # valores recomendados para zram (swap rápido, sem leitura antecipada)
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
  };
}
