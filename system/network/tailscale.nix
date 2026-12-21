# Rede privada entre os meus computadores: SSH na mesma rede (conexão direta pela LAN) ou de fora,
# sem abrir portas no roteador. Primeira vez em cada máquina: `sudo tailscale up` e entre na conta.
{
  services.tailscale = {
    enable = true;
    openFirewall = true; # porta UDP do tailscale, para conexão direta em vez de relay
  };

  services.resolved.enable = true; # tailscale e networkmanager registram o dns aqui: os nomes do tailscale (pole, nixos) continuam resolvendo ao trocar de rede
}
