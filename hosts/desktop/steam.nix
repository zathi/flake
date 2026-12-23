# Steam só no desktop (no notebook não uso): biblioteca no SSD de jogos (ssd.nix)
{
  config,
  pkgs,
  lib,
  username,
  ...
}:
let
  autostart = true; # steam abre minimizada junto com a sessão; false para desligar
in
{
  programs.steam = {
    enable = true; # no sistema: precisa de libs 32-bit e regras de controle
    package = pkgs.steamWithMillennium; # steam com o millennium: temas e plugins instalados pela loja dele dentro da steam (steambrew.app)
    extraCompatPackages = [ pkgs.proton-ge-bin ]; # proton-ge: mais jogos funcionando e correções extras
    extraPackages = [ pkgs.mangohud ]; # `mangohud %command%`: fps e uso de cpu/gpu na tela
  };

  # jogos no proton em wayland (PROTON_ENABLE_WAYLAND=1) tratam o LG como monitor principal; sem isso o wine pega o aoc
  # e, ao abrir um menu, manda o cursor para o centro dele: fica preso na borda esquerda do LG
  environment.sessionVariables.PROTON_WAYLAND_MONITOR = "DP-3";

  environment.systemPackages = [ pkgs.deadlock-mod-manager-cef ]; # mods do Deadlock (versão cef, a recomendada pelo projeto)

  home-manager.users.${username} = {
    livery.steam.enable = true; # tema livery no millennium (home/desktop/theme.nix): escolha "livery" e a variante nas configurações dele

    # a steam processa os shaders vulkan (fossilize) com poucos núcleos por padrão: usa os 12 threads da cpu do desktop
    home.file.".local/share/Steam/steam_dev.cfg".text = ''
      unShaderBackgroundProcessingThreads 12
    '';

    # botão "instalar" do site deadlockmods.app abre o mod manager
    xdg.mimeApps.defaultApplications = lib.genAttrs [
      "x-scheme-handler/deadlock-mod-manager"
      "x-scheme-handler/deadlock-modmanager"
      "x-scheme-handler/dlmm"
    ] (_: [ "Deadlock Mod Manager.desktop" ]);

    # abre na bandeja ao entrar no niri, para já estar pronta (e atualizada) na hora de jogar
    systemd.user.services.steam = lib.mkIf autostart {
      Unit = {
        Description = "Steam (minimizada)";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${lib.getExe config.programs.steam.package} -silent";
        KillMode = "process"; # parar o serviço não derruba um jogo aberto
        Environment = [ "PROTON_WAYLAND_MONITOR=DP-3" ]; # o mesmo para a steam que abre com a sessão
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
