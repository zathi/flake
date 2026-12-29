# Ditado por voz: OpenWhispr aberto na bandeja (o app e o acesso para colar estão em system/desktop.nix; os atalhos, em niri.nix e umbriel.nix)
{
  config,
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  openwhispr = inputs.openwhispr.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # O niri fixa o canto superior esquerdo quando a janela muda de tamanho: isto a devolve ao canto da tela mais próximo, para o texto crescer para dentro da tela
  ancora = pkgs.writeShellApplication {
    name = "openwhispr-ancora";
    runtimeInputs = [
      osConfig.programs.niri.package
      pkgs.jq
      pkgs.xdotool
    ];
    text = ''
      # com o painel do app aberto, a bolinha vira um popup dele e some junto quando ele fecha, sem o app notar: remapear a traz de volta
      resgata() {
        sleep 1
        niri msg -j windows | jq -e 'any(.[]; .app_id == "open-whispr")' >/dev/null && return 0
        local janela
        janela=$(xdotool search --onlyvisible --name '^(Voice Recorder|Gravador de voz)$' | head -n1) || return 0
        [ -n "$janela" ] || return 0 # escondida pelo próprio app
        xdotool windowunmap "$janela"
        sleep 0.3
        xdotool windowmap "$janela"
      }

      # uma linha por mudança de tamanho do indicador: id, workspace, direita?, embaixo? (centro da janela antes de crescer), largura, altura
      niri msg -j event-stream | jq --unbuffered -nr '
        def indicador: .app_id == "open-whispr" and (.title // "" | test("^(Voice Recorder|Gravador de voz)$"));
        foreach inputs as $e ({ janelas: {}, mudou: [], fechou: false };
          .mudou = [] | .fechou = ($e.WindowClosed != null)
          | (if $e.WindowsChanged then [$e.WindowsChanged.windows[] | select(indicador)]
             elif $e.WindowOpenedOrChanged then [$e.WindowOpenedOrChanged.window | select(indicador)]
             elif $e.WindowLayoutsChanged then
               .janelas as $j | [$e.WindowLayoutsChanged.changes[] | select($j[.[0] | tostring]) | $j[.[0] | tostring] + { layout: .[1] }]
             else [] end) as $novas
          | (if $e.WindowClosed then del(.janelas[$e.WindowClosed.id | tostring]) else . end)
          | reduce ($novas[] | select(.layout.tile_pos_in_workspace_view)) as $w (.;
              (.janelas[$w.id | tostring].layout.tile_size // $w.layout.tile_size) as $antes
              | (if .janelas[$w.id | tostring].layout.tile_size != $w.layout.tile_size then .mudou += [$w + { antes: $antes }] else . end)
              | .janelas[$w.id | tostring] = $w);
          if .fechou then "fechou" else .mudou[]
          | .layout as $l
          | [.id, .workspace_id, $l.tile_pos_in_workspace_view[0] + .antes[0] / 2, $l.tile_pos_in_workspace_view[1] + .antes[1] / 2, $l.tile_size[0], $l.tile_size[1]]
          | @tsv end)
      ' | while IFS=$'\t' read -r id ws cx cy w h; do
        if [ "$id" = fechou ]; then
          resgata &
          continue
        fi
        saida=$(niri msg -j workspaces | jq -r --argjson ws "$ws" '.[] | select(.id == $ws) | .output')
        read -r x y < <(niri msg -j outputs | jq -r --arg o "$saida" --argjson cx "$cx" --argjson cy "$cy" --argjson w "$w" --argjson h "$h" '
          .[$o].logical
          | [(if $cx > .width / 2 then .width - $w else 0 end), (if $cy > .height / 2 then .height - $h else 0 end)]
          | map(floor | if . < 0 then 0 else . end) | @tsv')
        niri msg action move-floating-window --id "$id" -x "$x" -y "$y" || true # a janela pode ter fechado no meio
      done
    '';
  };

  # O mesmo no umbriel, que já sabe posicionar a janela a partir de um canto
  ancoraUmbriel = pkgs.writeShellApplication {
    name = "openwhispr-ancora-umbriel";
    runtimeInputs = [
      osConfig.programs.umbriel.package
      pkgs.jq
    ];
    text = ''
      # uma linha por mudança de tamanho do indicador: id e canto mais próximo do centro que ela tinha antes de crescer
      umbriel subscribe windows,outputs | jq --unbuffered -nr '
        foreach inputs as $e ({ telas: [], janelas: {}, mudou: [] };
          .mudou = []
          | if $e.event == "outputs" then .telas = $e.data
            elif $e.event == "windows" then
              .janelas as $antes | .telas as $telas
              | [$e.data[] | select(.floating and .app_id == "open-whispr" and (.title // "" | test("^(Voice Recorder|Gravador de voz)$")))] as $agora
              | .mudou = [$agora[] | . as $w | $antes[.id] | select(. and (.w != $w.w or .h != $w.h))
                  | . as $a | ($telas[] | select(.name == $w.output)) as $t
                  | [$w.id,
                     (if $a.y + $a.h / 2 > $t.position.y + $t.logical_size.height / 2 then "bottom" else "top" end) + "_"
                     + (if $a.x + $a.w / 2 > $t.position.x + $t.logical_size.width / 2 then "right" else "left" end)]]
              | .janelas = ($agora | map({ key: .id, value: . }) | from_entries)
            else . end;
          .mudou[] | @tsv)
      ' | while IFS=$'\t' read -r id canto; do
        umbriel msg window-move-to "$canto" 0 0 --window "$id" || true # a janela pode ter fechado no meio
      done
    '';
  };

  # a janela da bolinha é maior que o desenho; o app tem um recorte próprio, mas ele morre e não volta
  atravessa = pkgs.runCommandCC "openwhispr-atravessa" {
    buildInputs = [
      pkgs.libx11
      pkgs.libxext
    ];
  } "$CC -O2 -Wall -Werror ${../../assets/openwhispr-atravessa.c} -o $out -lX11 -lXext";

  # Modelos locais (grátis, sem limite); escolher qual usar é no painel do app, que guarda isso fora do flake
  hf = "https://huggingface.co";
  whisperTurbo = pkgs.fetchurl {
    # voz para texto, quase 100 idiomas, usa a placa de vídeo
    url = "${hf}/ggerganov/whisper.cpp/resolve/5359861c739e955e79d9a303bcbc70fb988958b1/ggml-large-v3-turbo.bin";
    sha256 = "1fc70f774d38eb169993ac391eea357ef47c88757ef72ee5943879b7e8e2bc69";
  };
  textEdit = pkgs.fetchurl {
    # limpeza do ditado (pontuação, "ééé")
    url = "${hf}/OpenWhispr/openwhispr-text-edit-2b-GGUF/resolve/c4bd05d030210d4da0389a15e17e991e0d932c1b/openwhispr-text-edit-2b-v1-Q4_K_M.gguf";
    sha256 = "2e5df29a27a68d005b2fc32cc65c879f36b0f3cedf1d38f2e82bc838b6723f98";
  };
  ribbonSha = "a54417bd25b97572cf54699f306ad8e3cbddd0d3fb33dbc5ef271eb912e9e44e"; # a versão que o app 1.12.8 espera (parakeetCoreMlCatalog.js)
  ribbon =
    # voz para texto, 25 idiomas, rápido no processador
    pkgs.runCommand "openwhispr-ribbon-1"
      {
        nativeBuildInputs = [ pkgs.bzip2 ];
        src = pkgs.fetchurl {
          url = "${hf}/OpenWhispr/ribbon-1/resolve/54e728bc1eaa755c71c825240fd751088f534d08/onnx/sherpa-onnx-ribbon-1-clean-hybrid-int8.tar.bz2";
          sha256 = ribbonSha;
        };
      }
      ''
        mkdir $out
        tar -xjf $src -C $out --strip-components=1
        echo '{"sha256":"${ribbonSha}"}' > $out/.install-receipt.json # sem o recibo, o app baixa tudo de novo
      '';

  # escolhe pelo compositor da sessão
  iniciaAncora = pkgs.writeShellScript "openwhispr-ancora" ''
    if [ -n "$UMBRIEL_SOCKET" ]; then exec ${lib.getExe ancoraUmbriel}; fi
    exec ${lib.getExe ancora}
  '';

  # o app não conhece o umbriel: passar por river (também wlroots) o faz copiar com o wl-copy, senão o texto não chega aos apps wayland
  inicia = pkgs.writeShellScript "openwhispr-inicia" ''
    if [ -n "$UMBRIEL_SOCKET" ]; then export DESKTOP_SESSION=river; fi
    exec ${lib.getExe openwhispr} --hidden # sem abrir a janela principal
  '';
in
{
  systemd.user.services.openwhispr = {
    Unit = {
      Description = "OpenWhispr (ditado por voz)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = inicia;
      Restart = "on-failure"; # volta sozinho se cair; sair pela bandeja continua fechando
      Environment = "SWAYSOCK=/dev/null"; # faz o app colar com o wtype: no niri ele usaria um teclado virtual que perde parte das colagens
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.openwhispr-ancora = {
    Unit = {
      Description = "Mantém o indicador do OpenWhispr no canto da tela";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = iniciaAncora;
      Restart = "always"; # o fluxo de eventos acaba se o compositor reiniciar
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.openwhispr-atravessa = {
    Unit = {
      Description = "Impede a bolinha do OpenWhispr de receber cliques e foco";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = atravessa;
      Restart = "always"; # cai junto com o xwayland
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # links em vez de home.file: um modelo que o próprio app atualizou (arquivo de verdade, diferente) fica como está
  home.activation.openwhisprModelos = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ligaModelo() {
      if [ -L "$2" ] || [ ! -e "$2" ] || cmp -s "$1" "$2"; then
        run mkdir -p "$(dirname "$2")"
        run ln -sfn "$1" "$2"
      fi
    }
    modelos="${config.xdg.cacheHome}/openwhispr"
    ligaModelo ${whisperTurbo} "$modelos/whisper-models/ggml-large-v3-turbo.bin"
    ligaModelo ${textEdit} "$modelos/models/openwhispr-text-edit-2b-v1-Q4_K_M.gguf"
    for arquivo in ${ribbon}/* ${ribbon}/.install-receipt.json; do
      ligaModelo "$arquivo" "$modelos/parakeet-models/openwhispr-ribbon-1/$(basename "$arquivo")"
    done
  '';

  xdg.mimeApps.defaultApplications."x-scheme-handler/openwhispr" = "openwhispr.desktop"; # volta do login pelo navegador
}
