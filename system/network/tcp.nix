{
  boot.kernel.sysctl = {
    # tcp bbr: downloads (steam) mais rápidos e menos atraso com a rede cheia
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };
}
