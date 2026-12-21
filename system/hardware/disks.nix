{
  services.udisks2.enable = true; # detecta e monta discos sem root (pendrives, hds externos)
  services.gvfs.enable = true; # lixeira, celulares (mtp) e discos no gerenciador de arquivos

  fileSystems."/".options = [ "noatime" ]; # raiz de cada host: não grava a hora de cada leitura (menos escrita no ssd)

  boot.supportedFilesystems = [
    "ntfs" # discos do windows
    "exfat" # pendrives e cartões sd
  ];
}
