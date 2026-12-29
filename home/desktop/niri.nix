# Configs do niri do hakuspace (github.com/hakuimaku/hakuspace), exceto monitores,
# mouse e layout do teclado, que são os meus.
{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  # ipc da shell (system/desktop.nix): pole call <alvo> <ação>
  pole =
    args:
    [
      (lib.getExe osConfig.programs.pole.package)
      "call"
    ]
    ++ args;

  wpctl = "${osConfig.services.pipewire.wireplumber.package}/bin/wpctl"; # volume e microfone (pipewire)
  playerctl = lib.getExe pkgs.playerctl; # play/pause/próxima (mpris)
  brightnessctl = lib.getExe pkgs.brightnessctl; # brilho da tela do notebook (sem efeito em monitor externo)

  # ditado (home/apps/openwhispr.nix): chama o app aberto pelo dbus, porque no niri ele não consegue registrar atalhos globais
  openwhispr = method: [
    "${osConfig.systemd.package}/bin/busctl"
    "--user"
    "call"
    "com.openwhispr.App"
    "/com/openwhispr/App"
    "com.openwhispr.App"
    method
  ];

  whenLocked = action: { _props.allow-when-locked = true; } // action; # funciona com a tela bloqueada

  # Copiar/colar universal: Ctrl+Shift+C/V no terminal (ghostty) e Ctrl+C/V nos outros apps
  clipboard =
    action: key:
    pkgs.writeShellScript "niri-${action}" ''
      app="$(${pkgs.niri}/bin/niri msg --json focused-window | ${pkgs.jq}/bin/jq -r '.app_id // empty')"
      if [ "$app" = "com.mitchellh.ghostty" ]; then
        exec ${pkgs.wtype}/bin/wtype -M ctrl -M shift -k ${key} -m shift -m ctrl
      else
        exec ${pkgs.wtype}/bin/wtype -M ctrl -k ${key} -m ctrl
      fi
    '';

  # trocar de workspace é com Page_Up/Page_Down (setas ↑/↓ andam na coluna); os números só movem a coluna
  workspaceBinds = lib.mergeAttrsList (
    map (n: {
      "Mod+Ctrl+${toString n}".move-column-to-workspace = n; # move a coluna para o workspace N
    }) (lib.range 1 9)
  );
in
{
  wayland.windowManager.niri = {
    enable = true;

    settings = {
      input = {
        keyboard = {
          xkb = {
            layout = "us,br";
            options = "caps:escape"; # Caps Lock vira Esc
          };
          numlock = { }; # liga o NumLock ao iniciar
        };
        mouse.accel-profile = "flat"; # sem aceleração
        touchpad = {
          tap = { }; # toque para clicar
          natural-scroll = { }; # rolagem invertida (estilo celular)
        };
      };

      cursor = {
        # mesmo cursor de home/desktop/theme.nix
        xcursor-theme = config.home.pointerCursor.name;
        xcursor-size = config.home.pointerCursor.size;
      };

      prefer-no-csd = { }; # pede para os apps não desenharem a própria barra de título
      screenshot-path = "~/Pictures/Screenshots/screenshot_%Y-%m-%d_%H-%M-%S.png";
      hotkey-overlay.skip-at-startup = { }; # não mostra a lista de atalhos ao iniciar a sessão

      overview = {
        zoom = 0.5; # tamanho dos workspaces na visão geral
        backdrop-color = "#050506"; # fundo da visão geral (livery)
        workspace-shadow = {
          softness = 50;
          spread = 15;
          offset._props = {
            x = 0;
            y = 10;
          };
          color = "#00000033"; # #000000ee
        };
      };

      layout = {
        gaps = 2; # espaço entre as janelas e até a borda da tela (px)
        background-color = "transparent"; # workspaces mostram o wallpaper do backdrop
        always-center-single-column = { }; # janela sozinha no workspace abre no centro
        preset-column-widths._children = [
          # larguras do switch-preset-column-width
          { proportion = 0.5; }
          { proportion = 0.65; }
          { proportion = 0.8; }
          { proportion = 1.0; }
        ];
        default-column-width.proportion = 0.5; # janela nova ocupa metade da tela

        focus-ring = {
          width = 1;
          active-color = "#00000000"; # transparente: o anel some sem perder a config
          inactive-color = "#00000000";
        };
        border.off = { };

        shadow = {
          on = { }; # sombra nas janelas
          draw-behind-window = true;
          softness = 20;
          spread = 5;
          offset._props = {
            x = 0;
            y = 0;
          };
          color = "rgba(0, 0, 0, 0.7)";
        };

        tab-indicator = {
          # indicador das abas em colunas no modo abas
          on = { };
          hide-when-single-tab = { };
          place-within-column = { };
          gap = 5;
          width = 4;
          length._props.total-proportion = 1.0;
          position = "right";
          gaps-between-tabs = 4;
          corner-radius = 16;
          # cores do livery dark (themes/niri/livery-dark.kdl do input livery-theme)
          active-color = "#A86BFF";
          inactive-color = "#2A2B2F";
          urgent-color = "#F2462E";
        };

        insert-hint.color = "#A86BFF80"; # onde a janela arrastada vai entrar (livery)
      };

      gestures = {
        dnd-edge-view-scroll = {
          # arrastar algo até a borda rola as colunas
          trigger-width = 30;
          delay-ms = 100;
          max-speed = 1500;
        };
        dnd-edge-workspace-switch = {
          # arrastar algo até o topo/base troca de workspace
          trigger-height = 50;
          delay-ms = 100;
          max-speed = 1500;
        };
        hot-corners.off = { }; # nenhum canto da tela abre a visão geral
      };

      environment = {
        ELECTRON_OZONE_PLATFORM_HINT = "auto"; # apps electron (vesktop, zapzap...) em wayland
        QT_QPA_PLATFORM = "wayland";
        QT_QPA_PLATFORMTHEME = "gtk3";
        QT_QPA_PLATFORMTHEME_QT6 = "gtk3";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        QT_AUTO_SCREEN_SCALE_FACTOR = "1";
        GDK_BACKEND = "wayland,x11";
        MOZ_ENABLE_WAYLAND = "1";
        MOZ_DBUS_REMOTE = "1";
        _JAVA_AWT_WM_NONREPARENTING = "1"; # minecraft e apps java
        SDL_VIDEODRIVER = "wayland,x11";
        CLUTTER_BACKEND = "wayland";
      };

      _children = [
        # Monitores
        {
          output = {
            _args = [ "HDMI-A-1" ]; # AOC 22B1WG5, à esquerda, em pé
            mode = "1920x1080@60.000";
            transform = "90"; # girado 90° (anti-horário): fica 1080x1920; "270" gira para o outro lado
            position._props = {
              x = 0;
              y = 0;
            };
            layout = {
              # em pé: cada coluna ocupa a largura toda e as janelas se empilham para baixo dentro dela
              default-column-width.proportion = 1.0;
              preset-column-widths._children = [
                { proportion = 1.0; }
                { proportion = 0.5; }
              ];
            };
          };
        }
        {
          output = {
            _args = [ "DP-3" ]; # LG UltraGear, à direita
            variable-refresh-rate._props.on-demand = true; # vrr só nas janelas com a regra de jogos (abaixo)
            mode = "1920x1080@143.981";
            transform = "normal";
            position._props = {
              x = 1080; # largura do aoc em pé
              y = 420; # centralizado na altura do aoc (1920 - 1080) / 2
            };
          };
        }

        # Regras de janela do hakuspace + a regra de VRR dos jogos
        {
          layer-rule = {
            # wallpaper da shell também aparece no fundo da visão geral (pole-wallpaper; shell-wallpaper era o nome antigo)
            match._props.namespace = "^(pole|shell)-wallpaper$";
            place-within-backdrop = true;
          };
        }
        {
          window-rule = {
            # jogos abrem no LG (o único com vrr) e ligam o vrr nele
            _children = [
              { match._props.app-id = "^steam_app_"; }
              { match._props.app-id = "^gamescope$"; }
              { match._props.app-id = "^org\\.vinegarhq\\.Sober$"; }
              { match._props.app-id = "^Minecraft"; }
            ];
            variable-refresh-rate = true;
            open-on-output = "DP-3"; # LG UltraGear; no notebook não existe e o niri ignora
          };
        }
        {
          window-rule = {
            # cantos arredondados em todas as janelas
            geometry-corner-radius = 16;
            clip-to-geometry = true;
          };
        }
        {
          window-rule = {
            # janela com foco "levanta" da tela: sombra grande e suave
            match._props.is-active = true;
            shadow = {
              on = { };
              softness = 41; # 25% menor (era 55)
              spread = 9; # era 12
              offset._props = {
                x = 0;
                y = 10; # era 14
              };
              color = "#000000bf"; # 75% de opacidade (era ff, 100%)
            };
          };
        }
        {
          window-rule = {
            # janelas sem foco ficam planas (sem sombra) e 80% opacas
            match._props.is-active = false;
            shadow.off = { };
            opacity = 0.92;
            draw-border-with-background = false; # nada pinta por trás da janela translúcida
          };
        }
        {
          window-rule = {
            # desfoque atrás das janelas transparentes
            match._props.app-id = ".*";
            background-effect = {
              xray = true;
              blur = true;
              noise = 0.05;
              saturation = 2;
            };
          };
        }
        {
          window-rule = {
            # picture-in-picture abre flutuando
            _children = [
              {
                match._props = {
                  app-id = "zen$";
                  title = "^Picture-in-Picture$";
                };
              }
              {
                match._props = {
                  app-id = "app.zen_browser.zen$";
                  title = "^Picture-in-Picture$";
                };
              }
            ];
            open-floating = true;
          };
        }
        {
          window-rule = {
            match._props.app-id = "Pinentry-gtk";
            open-floating = true;
            min-width = 400;
            min-height = 200;
          };
        }
        {
          window-rule = {
            # navegador abre maximizado
            _children = [
              { match._props.app-id = "zen"; }
              { match._props.app-id = "app.zen_browser.zen"; }
            ];
            open-maximized = true;
          };
        }
        {
          window-rule = {
            # diálogos do sistema (abrir/salvar arquivo) flutuando
            match._props.app-id = "^(xdg-desktop-portal-(gtk|gnome)|org\\.freedesktop\\.impl\\.portal\\.desktop\\.(gtk|gnome))$";
            open-floating = true;
            min-width = 400;
            min-height = 600;
          };
        }
        {
          window-rule = {
            # janelas do quickshell flutuando
            match._props.app-id = "qs";
            open-floating = true;
            min-width = 600;
            min-height = 800;
          };
        }
        {
          window-rule = {
            # indicador do ditado: flutua sem roubar o foco, senão o texto não é colado no app certo
            match._props.app-id = "^open-whispr$";
            exclude._props.title = "^(Control Panel|Painel de controle)$"; # a janela principal é normal
            open-floating = true;
            open-focused = false;
            shadow.off = { };
            opacity = 1.0; # sem a translucidez das janelas sem foco
            background-effect = {
              xray = false; # sem isso o wallpaper aparece atrás das partes transparentes
              blur = false;
              noise = 0;
              saturation = 1;
            };
          };
        }
        {
          window-rule = {
            # indicador do ditado abre no canto inferior esquerdo; o serviço openwhispr-ancora o mantém no canto quando cresce
            match._props = {
              app-id = "^open-whispr$";
              title = "^(Voice Recorder|Gravador de voz)$";
            };
            default-floating-position._props = {
              x = 0;
              y = 0;
              relative-to = "bottom-left";
            };
          };
        }
      ];

      binds = workspaceBinds // {
        "Mod+Shift+Slash".show-hotkey-overlay = { }; # lista de atalhos

        "Mod+Return" = {
          _props.hotkey-overlay-title = "Open a Terminal: Ghostty";
          spawn = "ghostty";
        };
        "Mod+Space" = {
          _props.hotkey-overlay-title = "Run an Application: Pole launcher";
          spawn = pole [
            "launcher"
            "toggle"
          ];
        };
        "Mod+D" = {
          _props = {
            repeat = false;
            hotkey-overlay-title = "Dictation: start/stop (OpenWhispr)";
          };
          spawn = openwhispr "Toggle";
        };
        "Mod+Shift+D" = {
          _props = {
            repeat = false;
            hotkey-overlay-title = "Dictation: cancel (OpenWhispr)";
          };
          spawn = openwhispr "CancelDictation";
        };
        "Super+Alt+S" = {
          # leitor de tela (liga/desliga)
          _props = {
            allow-when-locked = true;
            hotkey-overlay-title = null;
          };
          spawn-sh = "pkill orca || exec orca";
        };

        "XF86AudioRaiseVolume" = whenLocked {
          spawn = [
            wpctl
            "set-volume"
            "-l"
            "1" # no máximo 100%
            "@DEFAULT_AUDIO_SINK@"
            "5%+"
          ];
        };
        "XF86AudioLowerVolume" = whenLocked {
          spawn = [
            wpctl
            "set-volume"
            "@DEFAULT_AUDIO_SINK@"
            "5%-"
          ];
        };
        "XF86AudioMute" = whenLocked {
          spawn = [
            wpctl
            "set-mute"
            "@DEFAULT_AUDIO_SINK@"
            "toggle"
          ];
        };
        "XF86AudioMicMute" = whenLocked {
          spawn = [
            wpctl
            "set-mute"
            "@DEFAULT_AUDIO_SOURCE@"
            "toggle"
          ];
        };
        "XF86AudioPlay" = whenLocked {
          spawn = [
            playerctl
            "play-pause"
          ];
        };
        "XF86AudioStop" = whenLocked {
          spawn = [
            playerctl
            "stop"
          ];
        };
        "XF86AudioPrev" = whenLocked {
          spawn = [
            playerctl
            "previous"
          ];
        };
        "XF86AudioNext" = whenLocked {
          spawn = [
            playerctl
            "next"
          ];
        };
        "XF86MonBrightnessUp" = whenLocked {
          spawn = [
            brightnessctl
            "--class=backlight"
            "set"
            "5%+"
          ];
        };
        "XF86MonBrightnessDown" = whenLocked {
          spawn = [
            brightnessctl
            "--class=backlight"
            "--min-value=1" # não apaga a tela no 0%
            "set"
            "5%-"
          ];
        };

        "Mod+Grave" = {
          _props.repeat = false; # não repete segurando a tecla
          toggle-overview = { }; # visão geral dos workspaces
        };
        "Mod+Q" = {
          _props.repeat = false;
          close-window = { };
        };

        "Mod+Left".focus-column-left = { };
        "Mod+Down".focus-window-down = { }; # janela de baixo na mesma coluna (igual Mod+J)
        "Mod+Up".focus-window-up = { };
        "Mod+Right".focus-column-right = { };
        "Mod+H".focus-column-left = { };
        "Mod+J".focus-window-down = { };
        "Mod+K".focus-window-up = { };
        "Mod+L".focus-column-right = { };

        "Mod+Ctrl+Left".move-column-left = { };
        "Mod+Ctrl+Down".move-window-down = { }; # move a janela dentro da coluna (igual Mod+Ctrl+J)
        "Mod+Ctrl+Up".move-window-up = { };
        "Mod+Ctrl+Right".move-column-right = { };
        "Mod+Ctrl+H".move-column-left = { };
        "Mod+Ctrl+J".move-window-down = { };
        "Mod+Ctrl+K".move-window-up = { };
        "Mod+Ctrl+L".move-column-right = { };

        "Mod+Home".focus-column-first = { };
        "Mod+End".focus-column-last = { };
        "Mod+Ctrl+Home".move-column-to-first = { };
        "Mod+Ctrl+End".move-column-to-last = { };

        "Mod+Shift+Left".focus-monitor-left = { };
        "Mod+Shift+Down".focus-monitor-down = { }; # igual Mod+Shift+J
        "Mod+Shift+Up".focus-monitor-up = { };
        "Mod+Shift+Right".focus-monitor-right = { };
        "Mod+Shift+H".focus-monitor-left = { };
        "Mod+Shift+J".focus-monitor-down = { };
        "Mod+Shift+K".focus-monitor-up = { };
        "Mod+Shift+L".focus-monitor-right = { };

        "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = { };
        "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = { };
        "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = { };
        "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = { };
        "Mod+Shift+Ctrl+H".move-column-to-monitor-left = { };
        "Mod+Shift+Ctrl+J".move-column-to-monitor-down = { };
        "Mod+Shift+Ctrl+K".move-column-to-monitor-up = { };
        "Mod+Shift+Ctrl+L".move-column-to-monitor-right = { };

        "Mod+Page_Down".focus-workspace-down = { }; # um workspace por vez
        "Mod+Page_Up".focus-workspace-up = { };
        "Mod+Ctrl+Page_Down".move-column-to-workspace-down = { }; # leva a coluna junto
        "Mod+Ctrl+Page_Up".move-column-to-workspace-up = { };
        "Mod+Shift+Page_Down".move-workspace-down = { }; # muda o workspace de posição
        "Mod+Shift+Page_Up".move-workspace-up = { };

        "Mod+WheelScrollDown" = {
          _props.cooldown-ms = 150; # evita trocar vários workspaces de uma vez
          focus-workspace-down = { };
        };
        "Mod+WheelScrollUp" = {
          _props.cooldown-ms = 150;
          focus-workspace-up = { };
        };
        "Mod+Ctrl+WheelScrollDown" = {
          _props.cooldown-ms = 150;
          move-column-to-workspace-down = { };
        };
        "Mod+Ctrl+WheelScrollUp" = {
          _props.cooldown-ms = 150;
          move-column-to-workspace-up = { };
        };
        "Mod+WheelScrollRight".focus-column-right = { };
        "Mod+WheelScrollLeft".focus-column-left = { };
        "Mod+Ctrl+WheelScrollRight".move-column-right = { };
        "Mod+Ctrl+WheelScrollLeft".move-column-left = { };
        "Mod+Shift+WheelScrollDown".focus-column-right = { };
        "Mod+Shift+WheelScrollUp".focus-column-left = { };
        "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = { };
        "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = { };

        "Mod+BracketLeft".consume-or-expel-window-left = { }; # junta/separa a janela da coluna à esquerda
        "Mod+BracketRight".consume-or-expel-window-right = { };
        "Mod+Shift+Comma".consume-window-into-column = { }; # puxa a janela da direita para esta coluna
        "Mod+Shift+Period".expel-window-from-column = { }; # tira a janela da coluna

        "Mod+R".switch-preset-column-width = { }; # alterna entre as larguras pré-definidas
        "Mod+Shift+R".switch-preset-column-width-back = { };
        "Mod+Ctrl+Shift+R".switch-preset-window-height = { };
        "Mod+Ctrl+R".reset-window-height = { };
        "Mod+F".maximize-column = { };
        "Mod+Shift+F".fullscreen-window = { };
        "Mod+Ctrl+F".maximize-window-to-edges = { }; # "tela cheia" que deixa a barra visível: sem espaços nem bordas
        "Mod+M".expand-column-to-available-width = { }; # ocupa o espaço livre na tela
        "Mod+Y".center-column = { };
        "Mod+C".spawn = "${clipboard "copy" "c"}"; # copiar (ctrl+shift+c no ghostty)
        "Mod+V".spawn = "${clipboard "paste" "v"}"; # colar (ctrl+shift+v no ghostty)
        "Mod+Ctrl+C".center-visible-columns = { };

        "Mod+Minus".set-column-width = "-10%";
        "Mod+Equal".set-column-width = "+10%";
        "Mod+Shift+Minus".set-window-height = "-10%";
        "Mod+Shift+Equal".set-window-height = "+10%";

        "Mod+T".toggle-window-floating = { };
        "Mod+Shift+V".switch-focus-between-floating-and-tiling = { };
        "Mod+W".toggle-column-tabbed-display = { }; # coluna em abas

        "Print".screenshot = { }; # seleciona uma área
        "Ctrl+Print".screenshot-screen = { };
        "Alt+Print".screenshot-window = { };

        "Mod+Shift+E".quit = { }; # sai do Niri (pede confirmação)
        "Ctrl+Alt+Delete".quit = { };
        "Mod+Shift+P".power-off-monitors = { }; # desliga as telas (voltam ao mexer no teclado/mouse)
      };
    };

    # Animações do hakuspace (github.com/hakuimaku/hakuspace): animations.kdl + abrir/fechar janela do niri-animation.kdl
    # ficam em kdl porque têm shaders
    extraConfig = ''
      animations {
          on
          slowdown 1.7


          horizontal-view-movement {
              spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
          }

          window-movement {
              spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
          }

          window-resize {
              spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
          }

          config-notification-open-close {
              spring damping-ratio=0.6 stiffness=1000 epsilon=0.001
          }

          exit-confirmation-open-close {
              spring damping-ratio=0.6 stiffness=500 epsilon=0.01
          }

          screenshot-ui-open {
              duration-ms 200
              curve "ease-out-quad"
          }

          overview-open-close {
              spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
          }

          recent-windows-close {
              spring damping-ratio=1.0 stiffness=800 epsilon=0.001
          }

          workspace-switch {
              spring damping-ratio=1.2 stiffness=1000 epsilon=0.0001
          }

          window-open {
              duration-ms 150 // abre um pouco mais rápido (com o slowdown 1.7: ~255ms)
              curve "ease-out-quad"
              custom-shader r"
                  vec4 open_circular_iris_tl(vec3 coords_geo, vec3 size_geo) {
                      vec3 coords_tex = niri_geo_to_tex * coords_geo;
                      vec2 uv = coords_tex.st;

                      float p = niri_clamped_progress;

                      vec2 center = vec2(0.0, 0.0);

                      vec2 aspect_uv = uv - center;
                      aspect_uv.x *= size_geo.x / max(size_geo.y, 1.0);

                      float dist = length(aspect_uv);

                      float max_radius = length(vec2(1.0 * (size_geo.x / max(size_geo.y, 1.0)), 1.0));
                      float current_radius = max_radius * p;

                      float feather = 0.03;

                      if (dist > current_radius) {
                          return vec4(0.0);
                      }

                      vec4 color = texture2D(niri_tex, uv);

                      float alpha = smoothstep(current_radius, current_radius - feather, dist);
                      color *= alpha;

                      color *= smoothstep(0.0, 0.2, p);

                      return color;
                  }

                  vec4 open_color(vec3 coords_geo, vec3 size_geo) {
                      return open_circular_iris_tl(coords_geo, size_geo);
                  }
              "
          }

          window-close {
              duration-ms 200
              curve "ease-out-quad"
              custom-shader r"
                  vec4 close_circular_iris_tl(vec3 coords_geo, vec3 size_geo) {
                      vec3 coords_tex = niri_geo_to_tex * coords_geo;
                      vec2 uv = coords_tex.st;

                      float p = niri_clamped_progress;

                      vec2 center = vec2(0.0, 0.0);

                      vec2 aspect_uv = uv - center;
                      aspect_uv.x *= size_geo.x / max(size_geo.y, 1.0);

                      float dist = length(aspect_uv);

                      float max_radius = length(vec2(1.0 * (size_geo.x / max(size_geo.y, 1.0)), 1.0));
                      float current_radius = max_radius * (1.0 - p);

                      float feather = 0.03;

                      if (dist > current_radius) {
                          return vec4(0.0);
                      }

                      vec4 color = texture2D(niri_tex, uv);

                      float alpha = smoothstep(current_radius, current_radius - feather, dist);
                      color *= alpha;

                      color *= smoothstep(1.0, 0.8, p);

                      return color;
                  }

                  vec4 close_color(vec3 coords_geo, vec3 size_geo) {
                      return close_circular_iris_tl(coords_geo, size_geo);
                  }
              "
          }
      }
    '';
  };
}
