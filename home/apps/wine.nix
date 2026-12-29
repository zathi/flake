# Programas do Windows: o exe-sandbox (pkgs/exe-sandbox.nix) como app padrão para .exe e .msi
{ pkgs, ... }:
let
  mimeTypes = [
    "application/x-ms-dos-executable"
    "application/x-msdownload"
    "application/x-ms-shortcut"
    "application/x-msi"
    "application/x-ms-installer"
  ];
in
{
  home.packages = [ pkgs.exe-sandbox ];

  xdg.desktopEntries = {
    exe-sandbox = {
      name = "Wine isolado";
      comment = "Roda programas do Windows sem acesso à sua home";
      exec = "exe-sandbox %f";
      icon = "wine";
      noDisplay = true; # só aparece no "abrir com" (dois cliques num .exe já abre aqui)
      mimeType = mimeTypes;
      actions.offline = {
        name = "Abrir sem internet";
        exec = "exe-sandbox --offline %f";
      };
    };
    exe-sandbox-config = {
      name = "Configurar o Wine isolado";
      comment = "winecfg do Wine isolado (versão do Windows, DLLs, tela)";
      exec = "exe-sandbox winecfg";
      icon = "wine";
      categories = [
        "System"
        "Emulator"
      ];
    };
  };

  xdg.mimeApps.defaultApplications = builtins.listToAttrs (
    map (type: {
      name = type;
      value = [ "exe-sandbox.desktop" ];
    }) mimeTypes
  );
}
