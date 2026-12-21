{
  self,
  inputs,
  username,
  ...
}:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true; # usa o mesmo pkgs do sistema
    useUserPackages = true; # instala os pacotes em /etc/profiles
    backupFileExtension = "hm-backup"; # renomeia arquivos existentes em vez de falhar
    extraSpecialArgs = { inherit self inputs; };

    users.${username} = {
      imports = [
        (inputs.import-tree ./desktop) # ambiente gráfico (niri)
        (inputs.import-tree ./essentials) # o básico do sistema: mídia, arquivos, pendrives, notificações
        (inputs.import-tree ./apps) # programas gráficos
        (inputs.import-tree ./shell) # fish e prompt
        (inputs.import-tree ./cli) # ferramentas de terminal
        (inputs.import-tree ./dev) # linguagens e toolchains
        (inputs.import-tree ./games) # jogos e launchers
      ];

      home = {
        inherit username;
        homeDirectory = "/home/${username}";
        stateVersion = "26.05"; # não mudar: versão da primeira instalação
      };

      programs.home-manager.enable = true;
    };
  };
}
