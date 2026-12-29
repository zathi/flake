# O usuário: conta, shell, idioma e o home-manager, que carrega tudo de home/
{
  self,
  inputs,
  pkgs,
  username,
  ...
}:
{
  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "wheel" # sudo
      "networkmanager"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAOEOgQNRPabculKvlFEMV/bK2JNvGveJr0Djl1IVA9Y" # laptop
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINd9iHgD2zmJAc3vAvsLWMgqapDxCw2U8ZSDQ/HZ03Lf" # desktop
    ];
  };

  programs.fish.enable = true; # necessário para usar o fish como shell de login

  time.timeZone = "America/Sao_Paulo";

  i18n = {
    defaultLocale = "en_US.UTF-8"; # sistema e mensagens em inglês
    extraLocaleSettings = builtins.listToAttrs (
      # data, hora, moeda e medidas no padrão brasileiro
      map
        (name: {
          inherit name;
          value = "pt_BR.UTF-8";
        })
        [
          "LC_ADDRESS"
          "LC_IDENTIFICATION"
          "LC_MEASUREMENT"
          "LC_MONETARY"
          "LC_NAME"
          "LC_NUMERIC"
          "LC_PAPER"
          "LC_TELEPHONE"
          "LC_TIME"
        ]
    );
  };

  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true; # usa o mesmo pkgs do sistema
    useUserPackages = true; # instala os pacotes em /etc/profiles
    backupFileExtension = "hm-backup"; # renomeia arquivos existentes em vez de falhar
    extraSpecialArgs = { inherit self inputs; };

    users.${username} = {
      imports = [ (inputs.import-tree ../home) ]; # todo .nix de home/ (os que começam com "_" ficam de fora)

      home = {
        inherit username;
        homeDirectory = "/home/${username}";
        stateVersion = "26.05"; # não mudar: versão da primeira instalação
      };

      programs.home-manager.enable = true;
    };
  };
}
