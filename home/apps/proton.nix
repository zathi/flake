# Proton: senhas, VPN e arquivos, com app e linha de comando (o Drive só tem linha de comando no Linux)
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    proton-pass
    proton-pass-cli # comando: pass-cli
    (proton-vpn.overridePythonAttrs { dontCheckPythonMetadata = true; }) # comando: protonvpn-app; a checagem do nixpkgs falha só pelo nome do pacote, tirar quando ele corrigir
    proton-vpn-cli # comando: protonvpn
    proton-drive-cli # comando: proton-drive
  ];
}
