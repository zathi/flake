# Jogos nos dois computadores: gamemode, gamescope e o Sober (Roblox). A Steam é só do desktop (hosts/desktop/steam.nix)
{ username, ... }:
{
  programs.gamemode = {
    # `gamemoderun %command%` nas opções de inicialização da steam
    enable = true;
    settings.general = {
      desiredgov = "performance"; # cpu no máximo enquanto o jogo roda
      renice = 10; # prioridade maior para o processo do jogo
    };
  };

  users.users.${username}.extraGroups = [ "gamemode" ]; # permite o renice

  programs.gamescope = {
    enable = true; # `gamescope -f -- %command%`: roda o jogo isolado, com menos atraso
    capSysNice = true;
  };

  # Roblox: o sober só existe como flatpak (a config dele fica em home/apps/games.nix)
  services.flatpak = {
    packages = [ "org.vinegarhq.Sober" ];
    overrides.settings."org.vinegarhq.Sober".Environment = {
      # cache de shaders maior: menos travadas
      __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
      __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
    };
  };
}
