{ pkgs, inputs, ... }:
let
  # fetch do areofyl: logo do NixOS girando em 3D ao lado das infos
  # o do nixpkgs (2.3.0) ainda não tem campos custom_ nem o título user@host; voltar ao pkgs.fetch quando tiver
  fetch3d = pkgs.fetch.overrideAttrs {
    version = "2.3.0-unstable-2026-12-05";
    src = pkgs.fetchFromGitHub {
      owner = "areofyl";
      repo = "fetch";
      rev = "3430aa9425862b2e0d29bbbb94d82b451ef53dc0";
      hash = "sha256-arKQo5aGeSx3EbDr7fj90CeZxShsqwF36WRXw4TYWyc=";
    };
  };

  # `fetch`: gera a config com os valores do momento (o fetch só aceita campos custom estáticos)
  fetch = pkgs.writeShellApplication {
    name = "fetch";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gawk
    ];
    text = ''
      # HOME falso só para a config; termina com o nome do usuário porque o fetch conta os pacotes por ele
      home="''${XDG_RUNTIME_DIR:-/tmp}/fetch/$USER"
      mkdir -p "$home/.config/fetch"

      pc=$(cat /sys/class/dmi/id/product_name 2>/dev/null || true)
      case "$pc" in "" | "System Product Name" | "To Be Filled"*) pc=$(cat /sys/class/dmi/id/board_name 2>/dev/null || true) ;; esac
      age=$(( ($(date +%s) - $(stat -c %W /nix)) / 86400 ))
      gen=$(readlink /nix/var/nix/profiles/system); gen=''${gen#system-}; gen=''${gen%-link}
      shell=""
      if systemctl --user is-active -q pulsar 2>/dev/null; then
        shell="custom_Shell=Pulsar ($(quickshell --version | awk 'NR==1{print $1" "$2}'))"
      fi
      # SSDs além do /: um disk= por dispositivo montado (sem o /boot)
      root=$(awk '$2 == "/" { print $1 }' /proc/mounts)
      disks=$(awk -v root="$root" '$1 ~ "^/dev/" && $1 != root && $2 !~ "^/boot" && !seen[$1]++ { print "disk=" $2 }' /proc/mounts)

      cat > "$home/.config/fetch/config" <<EOF
      custom_PC=$pc
      cpu
      gpu
      disk
      memory
      ---
      os
      custom_Branch=nixos-unstable (${inputs.nixpkgs.shortRev})
      packages
      wm
      $shell
      ---
      custom_OS Age=$age days
      uptime
      custom_Generation=$gen
      $disks
      EOF

      HOME="$home" exec ${fetch3d}/bin/fetch -l NixOS "$@"
    '';
  };

  gray = "{#90}"; # cor das bordas das caixas
  boxTop = title: {
    type = "custom";
    format = "${gray}${title}";
  };
  boxBottom = boxTop "└────────────────────────────────────────────────────┘";
  # linha de uma caixa: chave colorida + valor
  line =
    type: key: color: extra:
    {
      inherit type key;
      keyColor = color;
    }
    // extra;
  cmd =
    key: color: text:
    line "command" key color { inherit text; };

  # marca da Livery (livery-mark.svg) em PNG, que é o que o protocolo do kitty aceita
  liveryMark = pkgs.runCommand "livery-mark.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
    rsvg-convert -w 512 -h 512 ${../../assets/livery-mark.svg} -o $out
  '';

  # `fastfetch` que pergunta ao terminal o tamanho da célula em pixels e calcula a largura da
  # imagem para ela ficar quadrada (o protocolo do kitty estica a imagem nas colunas x linhas dadas)
  fastfetchSquare = pkgs.writeShellApplication {
    name = "fastfetch";
    text = ''
      rows=13 # mesma altura do logo na config
      width=28 # sem resposta do terminal: células da GeistMono (0.6 x 1.3 em)
      if [ -t 1 ] && [ -r /dev/tty ]; then
        printf '\e[16t' > /dev/tty # resposta: ESC [ 6 ; altura ; largura t
        if IFS=';' read -rs -t 0.2 -d t -a cell < /dev/tty && [ "''${cell[2]:-0}" -gt 0 ]; then
          width=$(( (2 * rows * cell[1] + cell[2]) / (2 * cell[2]) )) # arredondado
        fi
      fi
      exec ${pkgs.fastfetch}/bin/fastfetch --logo-width "$width" "$@"
    '';
  };
in
{
  home.packages = [ fetch ];

  programs.fastfetch = {
    enable = true;
    package = fastfetchSquare;
    settings = {
      # marca da Livery como imagem (protocolo gráfico do kitty, que o Ghostty entende)
      logo = {
        type = "kitty-direct";
        source = "${liveryMark}";
        height = 13; # linhas das duas caixas no desktop (com 2 SSDs), para a imagem ter a altura das infos
        padding = {
          top = 2;
          right = 6;
          left = 2;
        };
      };
      display = {
        disableLinewrap = true;
        brightColor = false; # sem negrito: a Livery nunca usa bold
      };
      modules = [
        "break"
        "break"
        (boxTop "┌──────────────────────Hardware──────────────────────┐")
        (line "title" " User" "green" { format = "{user-name}@{host-name}"; })
        (line "disk" "│ ├󰋊" "green" { }) # uma linha por SSD montado
        (line "memory" "└ └󰍛" "green" { })
        boxBottom
        "break"
        (boxTop "┌───────────────────────System───────────────────────┐")
        (line "os" " Distro" "magenta" { format = "{name} {version}"; })
        (cmd "󰃭 OS Age" "magenta" ''echo "$(( ($(date +%s) - $(stat -c %W /nix)) / 86400 )) days"'') # dias desde a criação do /nix
        (cmd "󰥔 Uptime" "magenta"
          ''up=$(cut -d. -f1 /proc/uptime); d=$((up / 86400)) h=$((up % 86400 / 3600)) m=$((up % 3600 / 60)); if [ "$d" -gt 0 ]; then echo "''${d}d ''${h}h"; elif [ "$h" -gt 0 ]; then echo "''${h}h ''${m}m"; else echo "''${m}m"; fi''
        )
        (cmd "󰋚 Generation" "magenta"
          ''l=$(readlink /nix/var/nix/profiles/system); l=''${l#system-}; echo "''${l%-link}"''
        )
        boxBottom
        "break"
      ];
    };
  };
}
