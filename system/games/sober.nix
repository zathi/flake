# Roblox: o sober só existe como flatpak (a config dele fica em home/games/sober.nix)
{
  services.flatpak = {
    packages = [ "org.vinegarhq.Sober" ];
    overrides.settings."org.vinegarhq.Sober".Environment = {
      # cache de shaders maior: menos travadas
      __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
      __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
    };
  };
}
