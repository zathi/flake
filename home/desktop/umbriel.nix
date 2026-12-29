# Umbriel (github.com/noctalia-dev/umbriel): a config de niri.nix traduzida, para escolher na tela de login no lugar do niri.
# Quem mudar um atalho, regra ou monitor em niri.nix muda aqui também.
{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  umbriel = osConfig.programs.umbriel.package;

  spawn = args: "spawn ${lib.escapeShellArgs args}"; # o umbriel passa o comando pelo shell

  # ipc da shell (home/desktop/noctalia.nix): noctalia msg <comando>
  noctalia = command: "spawn ${lib.getExe config.programs.noctalia.package} msg ${command}";

  # ditado (home/apps/openwhispr.nix): chama o app aberto pelo dbus
  openwhispr =
    method:
    once (spawn [
      "${osConfig.systemd.package}/bin/busctl"
      "--user"
      "call"
      "com.openwhispr.App"
      "/com/openwhispr/App"
      "com.openwhispr.App"
      method
    ]);

  # funciona com a tela bloqueada
  whenLocked = command: {
    action = noctalia command;
    allow_when_locked = true;
  };

  # não repete segurando a tecla
  once = action: {
    inherit action;
    repeat = false;
  };

  # evita trocar vários workspaces de uma vez com a roda do mouse
  slow = action: {
    inherit action;
    cooldown_ms = 150;
  };

  # Copiar/colar universal: Ctrl+Shift+C/V no terminal (ghostty) e Ctrl+C/V nos outros apps
  clipboard =
    action: key:
    "spawn ${pkgs.writeShellScript "umbriel-${action}" ''
      app="$(${lib.getExe umbriel} focused-window --json | ${lib.getExe pkgs.jq} -r '.app_id // empty')"
      if [ "$app" = "com.mitchellh.ghostty" ]; then
        exec ${lib.getExe pkgs.wtype} -M ctrl -M shift -k ${key} -m shift -m ctrl
      else
        exec ${lib.getExe pkgs.wtype} -M ctrl -k ${key} -m ctrl
      fi
    ''}";

  # abrir e fechar janela: círculo que cresce do canto superior esquerdo (o mesmo desenho dos shaders do niri)
  iris = pkgs.writeText "umbriel-iris.glsl" ''
    vec4 animation(vec2 uv) {
      float p = umbriel_direction > 0.0 ? umbriel_clamped_progress : 1.0 - umbriel_clamped_progress;
      float aspect = umbriel_size.x / max(umbriel_size.y, 1.0);
      float dist = length(vec2(uv.x * aspect, uv.y));
      float radius = length(vec2(aspect, 1.0)) * p;
      float mask = 1.0 - smoothstep(radius - 0.03, radius, dist);
      // no fim da animação a janela aparece inteira, sem a borda suave no canto oposto
      mask = mix(mask, 1.0, smoothstep(0.97, 1.0, p));
      return umbriel_sample(uv) * mask * smoothstep(0.0, 0.2, p);
    }
  '';

  spring = damping: stiffness: { curve = "spring:${toString damping},${toString stiffness}"; };
  easeOutQuad = "0.3333,0.6667,0.6667,1.0";

  settings = {
    general = {
      show_cheatsheet = false; # não mostra a lista de atalhos ao iniciar a sessão
      focus_on_activate = true; # clicar numa notificação leva à janela, como no niri
    };

    input = {
      keyboard = {
        layout = "us,br";
        options = "caps:escape"; # Caps Lock vira Esc
        numlock_toggle = true; # liga o NumLock ao iniciar
      };
      mouse.accel_profile = "flat"; # sem aceleração
      touchpad = {
        tap = true; # toque para clicar
        natural_scroll = true; # rolagem invertida (estilo celular)
      };
      cursor = {
        # mesmo cursor de home/desktop/theme.nix
        theme = config.home.pointerCursor.name;
        size = config.home.pointerCursor.size;
      };
      drag_edge_scroll = {
        # arrastar algo até a borda rola as colunas
        trigger_zone = 30;
        delay_ms = 100;
        max_speed = 1500.0;
      };
    };

    hot_corners.top_left.enabled = false; # nenhum canto da tela abre a visão geral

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

    output = {
      "HDMI-A-1" = {
        # AOC 22B1WG5, à esquerda, em pé
        mode = "1920x1080@60";
        transform = "90"; # fica 1080x1920; "270" gira para o outro lado
        position = [
          0
          0
        ];
        layout.scrolling.default_extent_fraction = 1.0; # em pé: cada coluna ocupa a largura toda
      };
      "DP-3" = {
        # LG UltraGear, à direita
        mode = "1920x1080@143.981";
        vrr = "disabled"; # só nas janelas com a regra de jogos (abaixo)
        position = [
          1080 # largura do aoc em pé
          420 # centralizado na altura do aoc (1920 - 1080) / 2
        ];
      };
    };

    # larguras do Mod+R no AOC: só dá para defini-las por workspace, não por monitor
    workspace = map (index: {
      inherit index;
      output = "HDMI-A-1";
      layout.extent_presets = [
        0.5
        1.0
      ];
    }) (lib.range 1 9);

    layout = {
      mode = "scrolling";
      gap = 2; # espaço entre as janelas e até a borda da tela (px)
      extent_presets = [
        # larguras do Mod+R
        0.5
        0.65
        0.8
        1.0
      ];
      scrolling = {
        default_extent_fraction = 0.5; # janela nova ocupa metade da tela
        center_underfull_strip = true; # janela sozinha no workspace abre no centro
      };
    };

    appearance = {
      prefer_no_csd = true; # pede para os apps não desenharem a própria barra de título
      border_width = 0;
      corner_radius = 16; # cantos arredondados em todas as janelas
      shadow = {
        # a sombra da janela com foco; as sem foco não têm (regra abaixo)
        enabled = true;
        softness = 41;
        offset_x = 0;
        offset_y = 10;
      };
      blur = {
        enabled = true;
        optimized = true; # desfoca só o wallpaper (o xray do niri)
        client_requests = false; # apps gtk4 (ghostty) pedem para não ter desfoque: vale a regra abaixo
        noise = 0.05;
        brightness = 1.0;
        contrast = 1.0;
        saturation = 2.0;
      };
      tab_bar = {
        # indicador das abas em colunas no modo abas
        style = "indicator";
        position = "right";
        height = 4;
        gap = 5;
        tab_gap = 4;
        corner_radius = 16;
        hide_when_single = true;
      };
    };

    # cores do livery dark, as mesmas de niri.nix
    colors = {
      background = "#050506FF";
      backdrop = "#050506FF";
      accent_primary = "#A86BFFFF";
      error = "#F2462EFF";
      insert_hint = "#A86BFF80"; # onde a janela arrastada vai entrar
      shadow = "#000000BF";
      overview = {
        background_tint = "#00000000"; # sem cor por cima: o fundo da visão geral é o wallpaper
        workspace_background = "#00000000"; # workspaces transparentes sobre ele, como no niri
        badge = "#A86BFFFF";
      };
      tab_bar = {
        background = "#2A2B2FFF";
        active = "#A86BFFFF";
        active_unfocused = "#A86BFFFF";
        urgent = "#F2462EFF";
      };
    };

    overview = {
      zoom = 0.5; # tamanho dos workspaces na visão geral
      background_blur = false; # wallpaper nítido
      workspace_wallpaper = false; # sem repetir o wallpaper dentro de cada workspace
      # sem os números, títulos e botões de fechar em cada janela, que o niri não tem
      shortcuts = false;
      titles = false;
      close_buttons = false;
    };

    effects.preset.iris = {
      kind = "animation";
      shader = "${iris}";
    };

    # tempos do niri já com o slowdown de 1.7 (duração x 1.7, rigidez / 1.7²)
    animation = {
      windows_in = {
        duration_ms = 255;
        curve = easeOutQuad;
        effect = "iris";
      };
      windows_out = {
        duration_ms = 340;
        curve = easeOutQuad;
        effect = "iris";
      };
      windows_move = spring 1 277;
      windows_resize = spring 1 277;
      overview = spring 1 277;
      workspaces = spring 1.2 346;
    };

    window_rule = [
      {
        # desfoque atrás das janelas transparentes
        blur = true;
      }
      {
        # janelas sem foco ficam planas (sem sombra) e 92% opacas
        match.is_focused = false;
        shadow = false;
        opacity = 0.92;
      }
      {
        # jogos abrem no LG (o único com vrr) e ligam o vrr nele
        match.app_id = [
          "^steam_app_"
          "^gamescope$"
          "^org\\.vinegarhq\\.Sober$"
          "^Minecraft"
        ];
        vrr = "always"; # vale enquanto o jogo tem o foco
        default_output = "DP-3"; # LG UltraGear; no notebook não existe
      }
      {
        # navegador abre maximizado
        match.app_id = "zen";
        default_maximize = true;
      }
      {
        # picture-in-picture abre flutuando
        match = {
          app_id = "zen$";
          title = "^Picture-in-Picture$";
        };
        default_floating = true;
        default_maximize = false;
      }
      {
        # senha do gpg, diálogos do sistema (abrir/salvar arquivo) e janelas do quickshell flutuando
        match.app_id = [
          "Pinentry-gtk"
          "^(xdg-desktop-portal-(gtk|gnome)|org\\.freedesktop\\.impl\\.portal\\.desktop\\.(gtk|gnome))$"
          "qs"
        ];
        default_floating = true;
      }
      {
        # configurações da noctalia e o seletor de tela para compartilhar
        match.app_id = "^dev\\.noctalia\\.(Noctalia|UmbrielSharePicker)$";
        default_floating = true;
        default_floating_size_px = {
          width = 1020;
          height = 900;
        };
      }
      {
        # indicador do ditado: flutua sem roubar o foco, senão o texto não é colado no app certo
        match = {
          app_id = "^open-whispr$";
          title = "^(?!(Control Panel|Painel de controle)$)"; # a janela principal é normal
        };
        default_floating = true;
        default_focused = false;
        focus_on_activate = false;
        shadow = false;
        opacity = 1.0;
        blur = false; # sem isso o wallpaper aparece atrás das partes transparentes
        blur_client_requests = false;
        corner_radius = 0;
      }
      {
        # abre no canto inferior esquerdo; o serviço openwhispr-ancora o mantém no canto quando cresce
        match = {
          app_id = "^open-whispr$";
          title = "^(Voice Recorder|Gravador de voz)$";
        };
        default_position = {
          x = 0;
          y = 0;
          anchor = "bottom_left";
        };
      }
    ];

    # desfoque atrás dos painéis da noctalia; os que abrem por cima das janelas desfocam as janelas, não o wallpaper
    layer_rule = [
      {
        match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$";
        blur = true;
        blur_ignore_alpha = 0.4;
        blur_popups = true;
      }
      {
        match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
        blur_optimized = false;
      }
    ];

    # definir esta tabela descarta todos os atalhos padrão do umbriel
    keybinds =
      lib.mergeAttrsList (
        map (n: {
          "Mod+Ctrl+${toString n}" = "column-move-to-workspace --index ${toString n}"; # move a coluna para o workspace N
        }) (lib.range 1 9)
      )
      // {
        "Mod+Shift+Slash" = "cheatsheet-toggle"; # lista de atalhos

        "Mod+Return" = "spawn ghostty";
        #"Mod" = noctalia "panel-toggle control-center"; # um toque no Super abre o painel, como na pole
        "Mod+Space" = once (noctalia "panel-toggle launcher");
        "Mod+D" = openwhispr "Toggle"; # ditado: começa/para
        "Mod+Shift+D" = openwhispr "CancelDictation";

        # pela noctalia, que mostra o aviso na tela
        "XF86AudioRaiseVolume" = whenLocked "volume-up"; # no máximo 100%
        "XF86AudioLowerVolume" = whenLocked "volume-down";
        "XF86AudioMute" = whenLocked "volume-mute";
        "XF86AudioMicMute" = whenLocked "mic-mute";
        "XF86AudioPlay" = whenLocked "media toggle";
        "XF86AudioStop" = whenLocked "media stop";
        "XF86AudioPrev" = whenLocked "media previous";
        "XF86AudioNext" = whenLocked "media next";
        "XF86MonBrightnessUp" = whenLocked "brightness-up";
        "XF86MonBrightnessDown" = whenLocked "brightness-down";

        "Mod+Grave" = once "overview-toggle"; # visão geral dos workspaces
        "Mod+Q" = once "window-close";

        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down"; # janela de baixo na mesma coluna (igual Mod+J)
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";
        "Mod+H" = "window-focus-left";
        "Mod+J" = "window-focus-down";
        "Mod+K" = "window-focus-up";
        "Mod+L" = "window-focus-right";

        "Mod+Ctrl+Left" = "column-move-left";
        "Mod+Ctrl+Down" = "window-move-down"; # move a janela dentro da coluna (igual Mod+Ctrl+J)
        "Mod+Ctrl+Up" = "window-move-up";
        "Mod+Ctrl+Right" = "column-move-right";
        "Mod+Ctrl+H" = "column-move-left";
        "Mod+Ctrl+J" = "window-move-down";
        "Mod+Ctrl+K" = "window-move-up";
        "Mod+Ctrl+L" = "column-move-right";

        "Mod+Home" = "column-focus-first";
        "Mod+End" = "column-focus-last";
        "Mod+Ctrl+Home" = "column-move-to-first";
        "Mod+Ctrl+End" = "column-move-to-last";

        "Mod+Shift+Left" = "output-focus-left";
        "Mod+Shift+Down" = "output-focus-down"; # igual Mod+Shift+J
        "Mod+Shift+Up" = "output-focus-up";
        "Mod+Shift+Right" = "output-focus-right";
        "Mod+Shift+H" = "output-focus-left";
        "Mod+Shift+J" = "output-focus-down";
        "Mod+Shift+K" = "output-focus-up";
        "Mod+Shift+L" = "output-focus-right";

        "Mod+Shift+Ctrl+Left" = "column-move-to-output-left";
        "Mod+Shift+Ctrl+Down" = "column-move-to-output-down";
        "Mod+Shift+Ctrl+Up" = "column-move-to-output-up";
        "Mod+Shift+Ctrl+Right" = "column-move-to-output-right";
        "Mod+Shift+Ctrl+H" = "column-move-to-output-left";
        "Mod+Shift+Ctrl+J" = "column-move-to-output-down";
        "Mod+Shift+Ctrl+K" = "column-move-to-output-up";
        "Mod+Shift+Ctrl+L" = "column-move-to-output-right";

        "Mod+Page_Down" = "workspace-next"; # um workspace por vez
        "Mod+Page_Up" = "workspace-previous";
        "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next"; # leva a coluna junto
        "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
        "Mod+Shift+Page_Down" = "workspace-move-down"; # muda o workspace de posição
        "Mod+Shift+Page_Up" = "workspace-move-up";

        "Mod+WheelDown" = slow "workspace-next";
        "Mod+WheelUp" = slow "workspace-previous";
        "Mod+Ctrl+WheelDown" = slow "column-move-to-workspace-next";
        "Mod+Ctrl+WheelUp" = slow "column-move-to-workspace-previous";
        "Mod+WheelRight" = "window-focus-right";
        "Mod+WheelLeft" = "window-focus-left";
        "Mod+Ctrl+WheelRight" = "column-move-right";
        "Mod+Ctrl+WheelLeft" = "column-move-left";
        "Mod+Shift+WheelDown" = "window-focus-right";
        "Mod+Shift+WheelUp" = "window-focus-left";
        "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
        "Mod+Ctrl+Shift+WheelUp" = "column-move-left";

        "Mod+BracketLeft" = "window-consume-or-expel-left"; # junta/separa a janela da coluna à esquerda
        "Mod+BracketRight" = "window-consume-or-expel-right";
        "Mod+Shift+Comma" = "window-consume-from-right"; # puxa a janela da direita para esta coluna
        "Mod+Shift+Period" = "window-consume-or-expel-right"; # tira a janela da coluna

        "Mod+R" = "window-cycle-primary-extent"; # alterna entre as larguras pré-definidas
        "Mod+Shift+R" = "window-cycle-primary-extent-back";
        "Mod+Ctrl+Shift+R" = "window-cycle-secondary-extent";
        "Mod+Ctrl+R" = "window-set-secondary-extent 0.5"; # o umbriel não tem "voltar à altura automática": meia tela
        "Mod+F" = "window-toggle-maximize";
        "Mod+Shift+F" = "window-toggle-fullscreen";
        "Mod+Ctrl+F" = "window-toggle-maximize-to-edges"; # "tela cheia" que deixa a barra visível: sem espaços nem bordas
        "Mod+M" = "window-set-primary-extent 1.0"; # o umbriel não tem "ocupar só o espaço livre": largura toda
        "Mod+Y" = "column-center";
        "Mod+C" = clipboard "copy" "c"; # copiar (ctrl+shift+c no ghostty)
        "Mod+V" = clipboard "paste" "v"; # colar (ctrl+shift+v no ghostty)
        "Mod+Ctrl+C" = "column-center"; # o umbriel não centraliza várias colunas juntas

        "Mod+Minus" = "window-modify-primary-extent -0.1";
        "Mod+Equal" = "window-modify-primary-extent +0.1";
        "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
        "Mod+Shift+Equal" = "window-modify-secondary-extent +0.1";

        "Mod+T" = "window-toggle-floating";
        "Mod+Shift+V" = "window-focus-switch-floating";
        "Mod+W" = "column-toggle-tabbed"; # coluna em abas

        "Print" = once (noctalia "screenshot-region"); # seleciona uma área
        "Ctrl+Print" = once (noctalia "screenshot-fullscreen");
        "Alt+Print" = once (noctalia "screenshot-window");

        "Mod+Shift+E" = "session-quit"; # sai do Umbriel (pede confirmação)
        "Ctrl+Alt+Delete" = "session-quit";
        "Mod+Shift+P" = once "dpms-off"; # desliga as telas
      };
  };

  # valida no build, como o módulo do niri faz com o niri validate
  configFile = pkgs.runCommand "umbriel-config.toml" { nativeBuildInputs = [ umbriel ]; } ''
    cp ${(pkgs.formats.toml { }).generate "config.toml" settings} config.toml
    HOME=$PWD XDG_RUNTIME_DIR=$PWD umbriel config validate -c config.toml
    cp config.toml $out
  '';
in
{
  xdg.configFile."umbriel/config.toml".source = configFile;
}
