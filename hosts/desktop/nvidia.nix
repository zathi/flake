{
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # jogos 32-bit (steam/proton)
  };

  services.xserver.videoDrivers = [ "nvidia" ]; # carrega o driver mesmo sem X11
  boot.kernelParams = [ "nvidia.NVreg_UsePageAttributeTable=1" ]; # melhora o desempenho da gpu na cpu amd

  # cache de shaders do driver sem limite de 1 GB: o que o jogo compila fica salvo entre reinícios
  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  hardware.nvidia = {
    modesetting.enable = true; # necessário para wayland (niri)
    open = true; # módulo de kernel aberto (RTX 2060 é suportada)
  };
}
