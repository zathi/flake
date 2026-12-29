# Desktop (pole): Ryzen + RTX 2060, SSD de jogos, dual boot com o Windows
{
  imports = [
    ./hardware-configuration.nix
    ./steam.nix
    ./wheel.nix
  ];

  networking.hostName = "pole"; # igual ao nome em hosts/default.nix

  boot.loader.limine.secureBoot = {
    # chaves próprias (sbctl); sem isso a máquina não inicia
    enable = true;
    autoGenerateKeys = true;
    autoEnrollKeys.enable = false;
  };

  boot.loader.limine.extraEntries = ''
    /Windows
      protocol: efi_boot_entry
      entry: Windows Boot Manager
  ''; # entrada do windows no menu do limine

  # NVIDIA
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # jogos 32-bit (steam/proton)
  };

  services.xserver.videoDrivers = [ "nvidia" ]; # carrega o driver mesmo sem X11
  boot.kernelParams = [ "nvidia.NVreg_UsePageAttributeTable=1" ]; # melhora o desempenho da gpu na cpu amd

  # cache de shaders do driver sem limite de 1 GB: o que o jogo compila fica salvo entre reinícios
  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  hardware.nvidia = {
    modesetting.enable = true; # necessário para wayland (niri)
    open = true; # módulo de kernel aberto (RTX 2060 é suportada)
  };

  fileSystems."/mnt/ssd" = {
    # SSD de jogos (NVMe Kingston 1 TB, biblioteca da Steam)
    device = "/dev/disk/by-label/ssd";
    fsType = "ext4";
    options = [
      "noatime" # não grava a hora de cada leitura
      "nofail" # se o disco faltar, o sistema inicia mesmo assim
      "x-systemd.device-timeout=5s" # espera no máximo 5s pelo disco no boot
    ];
  };

  # hub usb (0a05:7211, com os receptores 2.4GHz do mouse e do teclado) não acorda
  # sozinho quando um dispositivo conecta, então nunca deixa ele suspender
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0a05", ATTR{idProduct}=="7211", ATTR{power/control}="on"
  '';

  system.stateVersion = "26.05"; # não mudar: versão da primeira instalação
}
