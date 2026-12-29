# Aparência: tema Livery (github.com/zathi/livery-theme) em todos os apps, gtk/qt, fontes e cursor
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

  # ícones: o livery.icons (ligado pelo livery.enable) instala o tema livery e herda o adwaita no que faltar

  gtk = {
    enable = true;
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark"; # apps gtk4/libadwaita no modo escuro

  qt = {
    enable = true;
    platformTheme.name = "gtk3"; # apps qt (obs, prism launcher) pegam as cores do gtk
  };

  home.pointerCursor = {
    # mesmo cursor do niri nos apps gtk e x11
    enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 12;
    gtk.enable = true;
  };

  fonts.fontconfig.enable = true; # faz os apps acharem as fontes do home-manager

  home.packages = with pkgs; [
    geist-font # Geist e Geist Mono (zed)
    nerd-fonts.geist-mono # GeistMono Nerd Font (ghostty)
    nerd-fonts.symbols-only # ícones para as fontes sem Nerd Font
    dm-mono # tema system24 do vesktop
  ];
}
