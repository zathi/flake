# Ferramentas de terminal: git, ssh e programas soltos
{ inputs, pkgs, ... }:
{
  home.packages = with pkgs; [
    nix-search-tv # procura pacotes no nixpkgs/NixOS/home-manager
    proton-pass-cli # pass-cli: gerenciador de senhas
    ani-cli # anime no terminal
    tdf # leitor de pdf no terminal
    mangal # baixa mangá no terminal
    inputs.tuimessenger.packages.${pkgs.stdenv.hostPlatform.system}.default # `tuimessenger tui`
  ];

  programs.btop.enable = true; # monitor de cpu, memória, disco e rede
  programs.yt-dlp.enable = true;

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "zathi";
        email = "zathi@pm.me";
      };

      init.defaultBranch = "main";

      url."git@github.com:".insteadOf = [
        # usa SSH para qualquer URL do GitHub
        "https://github.com/"
        "http://github.com/"
        "git://github.com/"
      ];
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh"; # clona/pusha pela mesma chave SSH do git
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false; # sem os padrões antigos do home-manager

    settings."*" = {
      AddKeysToAgent = "yes"; # guarda a chave no ssh-agent no primeiro uso
      CheckHostIP = "yes";
      Compression = "no";
      ControlMaster = "no";
      ControlPath = "~/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
      HashKnownHosts = "yes"; # esconde os nomes dos hosts no known_hosts
      IdentitiesOnly = "yes"; # só tenta a chave definida abaixo
      ForwardAgent = "no";
      ForwardX11 = "no";
      ForwardX11Trusted = "no";
      ServerAliveInterval = 60; # mantém a conexão viva (segundos)
      ServerAliveCountMax = 3;
      UserKnownHostsFile = "~/.ssh/known_hosts";
      IdentityFile = "~/.ssh/id_ed25519";
    };

    # `ssh desktop` e `ssh laptop`: pelo tailscale, na mesma rede ou fora
    settings.desktop = {
      HostName = "pole"; # nome no tailscale (MagicDNS) = hostname
      User = "mad";
    };
    settings.laptop = {
      HostName = "nixos";
      User = "mad";
    };

    includes = [ "~/.ssh/config.d/*" ]; # hosts extras fora do repositório
  };

  services.ssh-agent.enable = true;
}
