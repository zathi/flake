# Rede: NetworkManager, SSH (só com chave) e Tailscale entre os meus computadores
#   Outro PC novo: `ssh-keygen -t ed25519`, cole o ~/.ssh/id_ed25519.pub em authorizedKeys (system/user.nix) e rebuild.
#   Tailscale, primeira vez em cada máquina: `sudo tailscale up` e entre na conta; depois `ssh desktop` / `ssh laptop`.
{
  networking.networkmanager.enable = true;

  services.openssh = {
    enable = true; # abre a porta 22 no firewall automaticamente
    settings = {
      PasswordAuthentication = false; # só entra com chave SSH
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.tailscale = {
    enable = true;
    openFirewall = true; # porta UDP do tailscale, para conexão direta em vez de relay
  };

  services.resolved.enable = true; # tailscale e networkmanager registram o dns aqui: os nomes do tailscale (pole, nixos) continuam resolvendo ao trocar de rede

  boot.kernel.sysctl = {
    # tcp bbr: downloads (steam) mais rápidos e menos atraso com a rede cheia
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };
}
