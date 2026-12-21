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
}
