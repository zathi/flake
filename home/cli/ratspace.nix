# Ratspace: tmux com apps gráficos, no TTY ou numa janela do niri/umbriel (guia: docs/ratspace.md)
{ inputs, pkgs, ... }:
let
  # Alt em vez de Super: dentro do niri e do umbriel, o Super é deles e não chega ao ratspace
  leader = "alt";
in
{
  home.packages = [
    (inputs.ratspace.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      doCheck = false; # só pula os testes da build, que falham no sandbox do nix; o programa é o mesmo
      # quatro mudanças: no TTY, onde ele só usa um monitor, prefere o LG (DP-3; sem ele, o primeiro que achar);
      # nas janelas, põe o nome da sessão no título, para as regras do niri e do umbriel; ao fechar, não quebra mais
      # na NVIDIA (double free); ao sair do TTY ou trocar de VT, devolve os portais e o D-Bus ao niri ou umbriel
      patches = (old.patches or [ ]) ++ [ ../../pkgs/ratspace.patch ];
    }))
  ];

  xdg.configFile."ratspace/ratspace.toml".source = (pkgs.formats.toml { }).generate "ratspace.toml" {
    output.max_fps = 144; # o padrão é 60; cada monitor ainda limita à taxa dele
    compositor.detach_on_close = true; # fechar a janela (Mod+Q) só desconecta, os programas continuam
    bindings = {
      multiplexer = { inherit leader; };
      space = { inherit leader; };
      move = { inherit leader; };
      resize = { inherit leader; };
    };
  };
}
