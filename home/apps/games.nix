# Jogos: Minecraft (Prism Launcher), Roblox Studio (Vinegar) e a config do Sober (Roblox, o flatpak está em system/games.nix)
{ lib, pkgs, ... }:
let
  # o sober reescreve o config.json pelo menu de configurações, então em vez de
  # substituir o arquivo, só ajusta estas chaves a cada rebuild
  soberSettings = {
    use_opengl = false; # vulkan: mais rápido na nvidia
    enable_gamemode = true;
    graphics_optimization_mode = "balanced"; # "performance" reduz a qualidade
    fflags.DFIntTaskSchedulerTargetFps = 9999; # tira o limite de 60 fps do roblox
  };
in
{
  home.packages = with pkgs; [
    prismlauncher
    vinegar # roblox studio no wine; abrir "Vinegar" no menu baixa e instala o studio na primeira vez
  ];

  # botão "Edit" do site e o login voltam para o studio
  xdg.mimeApps.defaultApplications = lib.genAttrs [
    "x-scheme-handler/roblox-studio"
    "x-scheme-handler/roblox-studio-auth"
  ] (_: [ "org.vinegarhq.Vinegar.desktop" ]);

  home.activation.soberConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    config="$HOME/.var/app/org.vinegarhq.Sober/config/sober/config.json"
    if [ -f "$config" ]; then
      ${pkgs.gnugrep}/bin/grep -v '^\s*//' "$config" \
        | ${lib.getExe pkgs.jq} --argjson s '${builtins.toJSON soberSettings}' \
          '. * $s | .fflags |= del(.FFlagExample)' > "$config.tmp" \
        && run mv "$config.tmp" "$config"
    fi
  '';
}
