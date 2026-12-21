# Tema Livery (github.com/zathi/livery-theme) em todo o sistema, pelo módulo do próprio repositório
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.livery-theme.homeModules.default ];

  livery = {
    enable = true; # tema em cada app que o módulo conhece
    variant = "dark"; # dark, light, high-contrast, night ou oled: troca em todos os apps de uma vez
    syntax = "muted"; # cores no código do zed: muted (um toque de cor) ou quiet (só neutros)

    niri.enable = false; # o livery.kdl põe um fundo sólido por cima do wallpaper: as cores dele estão à mão em niri.nix
    neovim.enable = false; # a config do lazyvim fica fora do flake e escolhe o próprio tema
    delta.enable = false; # não uso delta
    hyprland.enable = false;
    steam.enable = lib.mkDefault false; # só no desktop, que tem steam (hosts/desktop/steam.nix): no notebook criaria ~/.steam/steam como pasta
  };

  programs.nixcord.config.enabledThemes = [ "livery.theme.css" ]; # o módulo só coloca o arquivo na pasta do vesktop

  programs.fzf = {
    enable = true; # o módulo passa as cores por programs.fzf
    enableFishIntegration = false; # sem os atalhos do fzf no fish (ctrl+r, ctrl+t, alt+c)
  };

  gtk.iconTheme = {
    # o livery não traz ícones: adwaita é neutro e é o que o luciole espera (sem tema nenhum, ele fica sem ícones)
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3"; # apps qt (obs, prism launcher) pegam as cores do gtk
  };
}
