# Apps que são só uma linha; um app que ganhar configuração vai para um arquivo próprio
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    obs-studio
    obsidian # notas em Markdown
    sonora # streaming de música
  ];

  programs.zapzap.enable = true; # whatsapp web como app
}
