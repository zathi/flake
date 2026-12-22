# Abre .exe e .msi no Wine dentro de uma sandbox (bubblewrap): o programa só vê a pasta dele e um "C:" próprio
# em ~/.local/share/exe-sandbox, nunca o resto da home. O que ele grava na pasta dele (saves, configs) vai para uma
# camada em ~/.local/share/exe-sandbox/pastas: a pasta original nunca muda
{ pkgs, ... }:
let
  wine = pkgs.wineWow64Packages.stable; # wow64: roda 32 e 64 bits sem as libs de 32 bits no sistema

  exe-sandbox = pkgs.writeShellApplication {
    name = "exe-sandbox";
    runtimeInputs = [
      pkgs.bubblewrap
      pkgs.coreutils
    ];
    text = ''
      net=(--share-net)
      if [ "''${1:-}" = "--offline" ]; then
        net=() # sem internet
        shift
      fi
      if [ $# -eq 0 ]; then
        echo "uso: exe-sandbox [--offline] programa.exe|instalador.msi [argumentos]" >&2
        echo "     exe-sandbox [--offline] winecfg|regedit|uninstaller|... (comandos do wine)" >&2
        exit 1
      fi

      box="''${XDG_DATA_HOME:-$HOME/.local/share}/exe-sandbox" # a home de mentira do programa, com o prefixo do wine
      mkdir -p "$box/home"

      args=(
        --unshare-all "''${net[@]}" --die-with-parent --new-session
        --ro-bind /nix/store /nix/store
        --ro-bind /etc /etc
        --ro-bind-try /run/current-system/sw /run/current-system/sw # fontes do sistema
        --ro-bind-try /run/opengl-driver /run/opengl-driver # driver de vídeo (nvidia/mesa)
        --ro-bind /sys /sys
        --proc /proc
        --dev /dev
        --dev-bind-try /dev/dri /dev/dri
        --tmpfs /tmp
        --ro-bind-try /tmp/.X11-unix /tmp/.X11-unix # janela: o wine usa x11 (xwayland-satellite do niri)
        --dir "$XDG_RUNTIME_DIR"
        --ro-bind-try "$XDG_RUNTIME_DIR/pipewire-0" "$XDG_RUNTIME_DIR/pipewire-0" # som
        --ro-bind-try "$XDG_RUNTIME_DIR/pulse/native" "$XDG_RUNTIME_DIR/pulse/native"
        --bind "$box/home" "$HOME"
        --clearenv
        --setenv HOME "$HOME"
        --setenv PATH "${wine}/bin:${pkgs.nwjs}/bin:${pkgs.coreutils}/bin"
        --setenv DISPLAY "''${DISPLAY:-:0}"
        --setenv XDG_RUNTIME_DIR "$XDG_RUNTIME_DIR"
        --setenv LANG "''${LANG:-pt_BR.UTF-8}"
        --setenv WINEPREFIX "$HOME/.wine"
        --setenv WINEDEBUG "-all"
      )
      for dev in /dev/nvidia*; do
        [ -e "$dev" ] && args+=(--dev-bind "$dev" "$dev")
      done

      if [ -e "$1" ]; then
        file=$(realpath "$1")
        shift
        dir=$(dirname "$file")
        case "$HOME/" in
          "''${dir%/}"/*)
            # a pasta do programa é a home (ou acima dela): mostrar ela abriria a home inteira
            echo "exe-sandbox: coloque $(basename "$file") numa pasta só dele (ex.: ~/Downloads/programa/)" >&2
            exit 1
            ;;
        esac
        # camada gravável por cima da pasta (overlay): uma por pasta de programa, guardada entre execuções
        layer="$box/pastas/$(printf %s "$dir" | sha256sum | cut -c1-16)"
        mkdir -p "$layer/upper" "$layer/work"
        printf "%s\n" "$dir" >"$layer/origem" # de qual pasta é esta camada
        args+=(--overlay-src "$dir" --overlay "$layer/upper" "$layer/work" "$dir" --chdir "$dir")

        # jogo de rpg maker mv/mz: o .exe é só o nw.js para windows, que trava no wine; roda o mesmo jogo no nw.js nativo
        if [ -f "$dir/package.json" ] && { [ -f "$dir/www/js/rpg_core.js" ] || [ -f "$dir/js/rmmz_core.js" ]; }; then
          exec bwrap "''${args[@]}" nw "$dir" "$@"
        fi

        case "''${file,,}" in
          *.msi) exec bwrap "''${args[@]}" wine msiexec /i "$file" "$@" ;;
          *) exec bwrap "''${args[@]}" wine "$file" "$@" ;;
        esac
      fi

      exec bwrap "''${args[@]}" --chdir "$HOME" wine "$@" # winecfg, regedit, uninstaller...
    '';
  };

  mimeTypes = [
    "application/x-ms-dos-executable"
    "application/x-msdownload"
    "application/x-ms-shortcut"
    "application/x-msi"
    "application/x-ms-installer"
  ];
in
{
  home.packages = [ exe-sandbox ];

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
