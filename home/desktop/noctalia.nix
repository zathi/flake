# Noctalia (github.com/noctalia-dev/noctalia): a shell da sessão umbriel, no lugar da pole (que continua no niri).
# O que for mudado na tela de configurações dela vai para ~/.local/state/noctalia/settings.toml e vale mais que isto.
{
  lib,
  ...
}:
let
  # só na sessão do umbriel: este alvo não existe no niri
  target = [ "umbriel-session.target" ];
in
{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;

    settings = {
      shell = {
        setup_wizard_enabled = false; # já vem configurada daqui
        polkit_agent = true; # pede a senha de administrador
        launch_apps_as_systemd_services = true; # reiniciar a noctalia não fecha os apps abertos por ela
        screenshot = {
          # mesma pasta e nomes do niri; também copia
          directory = "~/Pictures/Screenshots";
          filename_pattern = "screenshot_%Y-%m-%d_%H-%M-%S";
          append_mode_suffix = false;
        };
      };

      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "Livery";
      };

      wallpaper = {
        directory = "~/Pictures/wallpapers"; # a mesma pasta da pole
        default.path = "~/Pictures/wallpapers/cat-and-pink-clouds.png"; # o inicial; troca-se pela própria noctalia
      };

      idle.behavior.lock = {
        # bloqueia depois de 30 min parado, como a pole
        enabled = true;
        timeout = 1800;
        action = "lock";
      };

    };

    # cores do livery dark (home/desktop/theme.nix)
    customPalettes.Livery = {
      version = 2;
      dark = {
        primary = "#A86BFF";
        on_primary = "#0B0B0C";
        secondary = "#3D8BFF";
        on_secondary = "#0B0B0C";
        tertiary = "#2FD67A";
        on_tertiary = "#0B0B0C";
        error = "#F2462E";
        on_error = "#0B0B0C";
        surface = "#0B0B0C";
        on_surface = "#ECEAE4";
        surface_container = "#141416";
        on_surface_variant = "#A4A39D";
        outline_variant = "#2A2B2F";
        hover = "#1E1F22";
        on_hover = "#ECEAE4";
        terminal = {
          background = "#0B0B0C";
          foreground = "#CFCDC6";
          cursor = "#A86BFF";
          cursor_text = "#0B0B0C";
          selection_bg = "#3A2855";
          selection_fg = "#ECEAE4";
          normal = {
            black = "#141416";
            red = "#F2462E";
            green = "#2FD67A";
            yellow = "#F5C518";
            blue = "#3D8BFF";
            magenta = "#A86BFF";
            cyan = "#36B0BC";
            white = "#CFCDC6";
          };
          bright = {
            black = "#6A6B70";
            red = "#FF7A66";
            green = "#5CF0A0";
            yellow = "#FFD84A";
            blue = "#8CBAFF";
            magenta = "#CBA8FF";
            cyan = "#74D5D0";
            white = "#ECEAE4";
          };
        };
      };
    };
  };

  # o módulo a ligaria em qualquer sessão gráfica; assim ela também fica pronta antes dos apps que usam a bandeja
  systemd.user.services.noctalia = {
    Unit = {
      PartOf = lib.mkForce target;
      After = lib.mkForce [ "umbriel.service" ];
      Before = [ "graphical-session.target" ];
    };
    Service = {
      Type = "notify";
      Restart = lib.mkForce "always"; # com a tela bloqueada, ela precisa voltar para pedir a senha
      RestartSec = 1;
    };
    Install.WantedBy = lib.mkForce target;
  };
}
