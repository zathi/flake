# Apps que são só uma linha; um app que ganhar configuração vai para um arquivo próprio
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    obs-studio
    # o módulo que lista as fontes não acha a libstdc++ e o erro é engolido; tirar quando o nixpkgs corrigir
    (obsidian.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        wrapProgram $out/bin/obsidian --prefix LD_LIBRARY_PATH : ${lib.getLib stdenv.cc.cc}/lib
      '';
    }))
    sonora # streaming de música
    gitcomet # interface para git
    disktree # mapa do uso do disco, para achar e apagar arquivos
    # terminais e agentes de IA (Claude Code, Codex...) lado a lado
    herdr-app
    herdr-core # `hc` no terminal
  ];

  programs.zapzap.enable = true; # whatsapp web como app
}
