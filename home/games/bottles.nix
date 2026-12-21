{ pkgs, ... }:
{
  home.packages = [
    (pkgs.bottles.override { removeWarningPopup = true; }) # programas e jogos de windows (wine); sem o aviso de "pacote não oficial" ao abrir
  ];
}
