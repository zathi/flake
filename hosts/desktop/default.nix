{
  imports = [
    ./hardware-configuration.nix
    ./ssd.nix
    ./nvidia.nix
    ./usb.nix
    ./steam.nix
    ./wheel.nix
    ./hyperline.nix
  ];

  networking.hostName = "pole";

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

  system.stateVersion = "26.05"; # não mudar: versão da primeira instalação
}
