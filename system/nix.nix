# O próprio Nix: flakes, pacotes do flake (pkgs/), nh e limpeza das gerações
{
  self,
  pkgs,
  username,
  ...
}:
{
  nix = {
    daemonCPUSchedPolicy = "idle"; # builds do nix só usam a cpu que sobra (não atrapalham jogos)
    daemonIOSchedClass = "idle";
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true; # deduplica arquivos iguais no /nix/store
      trusted-users = [ "@wheel" ];
    };
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [ self.overlays.default ]; # pacotes de pkgs/ (exe-sandbox, herdr-app) viram pkgs.<nome>
  };

  environment.systemPackages = [ pkgs.git ]; # necessário para flakes

  programs.nix-ld.enable = true; # roda binários prontos de outras distros (servidores de linguagem do Mason, o Claude Code)

  programs.nh = {
    enable = true;
    flake = "/home/${username}/flake"; # `nh os switch` sem precisar do caminho
    clean = {
      enable = true; # limpeza diária do /nix/store (fora do rebuild)
      dates = "daily";
      extraArgs = "--keep 5";
    };
  };

  # a cada rebuild, apaga as gerações além das 5 últimas (só os links, é instantâneo;
  # o espaço no /nix/store é liberado pelo nh clean diário)
  system.activationScripts.keep5generations = ''
    ${pkgs.nix}/bin/nix-env --profile /nix/var/nix/profiles/system --delete-generations +5 >/dev/null 2>&1 || true
  '';
}
