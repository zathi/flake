{ pkgs, ... }:
let
  # shader do cursor "lantern" (github.com/AlexArrufat/ghostty-lantern-cursor, versão linux, precisa do ghostty 1.4+)
  lanternCursor = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/AlexArrufat/ghostty-lantern-cursor/466ce50ca5c391836dde908e8de1d9005d1d9d87/lantern-cursor-linux.glsl";
    hash = "sha256-1xV2sGPFcT5RXfr3NujkFjBbvunnhbelwqm8zH37NUM=";
  };
in
{
  xdg.configFile."ghostty/shaders/lantern-cursor-linux.glsl".source = lanternCursor;
  xdg.configFile."xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n"; # terminal do xdg-terminal-exec ("abrir terminal aqui" no luciole); sem isso podia cair no kitty

  xdg.desktopEntries = {
    # o kitty continua instalado só para a tela de login (sysc-greet): some do launcher
    kitty = {
      name = "kitty";
      noDisplay = true;
    };
    kitty-open = {
      name = "kitty URL Launcher";
      noDisplay = true;
    };
  };

  programs.ghostty = {
    enable = true;
    enableFishIntegration = true; # o prompt continua sendo o starship

    settings = {
      custom-shader = "shaders/lantern-cursor-linux.glsl";
      custom-shader-animation = true;

      font-family = "GeistMono Nerd Font";
      cursor-style = "block";
      cursor-style-blink = false;
      shell-integration-features = "no-cursor"; # o fish não troca o cursor por barra

      window-padding-x = 8;
      window-padding-y = 8;
      window-decoration = "none"; # sem barra de título (o niri cuida das janelas)
      confirm-close-surface = false; # fecha sem perguntar
      copy-on-select = false;
      scrollback-limit = 100000000; # em bytes (~100 MB)
    };
  };
}
