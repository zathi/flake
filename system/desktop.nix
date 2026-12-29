# Ambiente gráfico: niri, tela de login, Pole (shell), Luciole (arquivos) e Flatpak
{
  config,
  inputs,
  lib,
  pkgs,
  username,
  ...
}:
{
  imports = [
    inputs.sysc-greet.nixosModules.default
    inputs.pole.nixosModules.default
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.openwhispr.nixosModules.default
  ];

  programs.niri.enable = true; # cria a sessão e liga portais, polkit e keyring (a config fica em home/desktop/niri.nix)

  programs.umbriel.enable = true; # outra sessão na tela de login, ao lado do niri (config em home/desktop/umbriel.nix)

  services.sysc-greet = {
    # tela de login
    enable = true;
    compositor = "niri";
    niriPackage = config.programs.niri.package; # sem isso, procura o niri no PATH
  };

  programs.pole = {
    enable = true; # minha shell (github.com/zathi/pole): launcher, wallpaper, notificações, ilha e pílulas
    autostart = true; # pole.service inicia com a sessão do niri
  };
  systemd.user.services.pole.unitConfig.ConditionEnvironment = "!UMBRIEL_SOCKET"; # na sessão umbriel a shell é a noctalia (home/desktop/noctalia.nix)

  # Gerenciador de arquivos: o Luciole (do projeto Noctalia), também usado nas janelas de "abrir/salvar arquivo"
  environment.systemPackages = with pkgs; [
    luciole
    brightnessctl # brilho da tela (teclas XF86MonBrightness)
    playerctl # play/pause/próxima (teclas de mídia)
    wl-clipboard # wl-copy e wl-paste
    pulseaudio # só o pactl: sem ele o openwhispr acha que todo uso do microfone é uma reunião
  ];
  programs.niri.useNautilus = false; # o módulo do niri registra o nautilus no dbus para o portal do gnome; agora quem faz isso é o luciole
  xdg.portal = {
    extraPortals = [ pkgs.luciole ]; # registra o portal dele e o serviço "mostrar na pasta" (FileManager1) no dbus
    config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce "luciole"; # no lugar do portal do gnome, que precisa do nautilus
    config.umbriel = {
      default = [
        "umbriel" # captura e compartilhamento de tela
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = "luciole";
      "org.freedesktop.impl.portal.Secret" = "gnome-keyring"; # senhas salvas, como no niri
    };
  };

  # ditado por voz: instala o app e o que ele usa para colar o texto (ydotoold e /dev/uinput); o resto está em home/apps/openwhispr.nix
  programs.openwhispr = {
    enable = true;
    users = [ username ]; # grupos ydotool e uinput (só valem depois de sair e entrar na sessão)
  };

  services.flatpak = {
    enable = true;
    packages = [ "com.spotify.Client" ]; # o sober (roblox) está em system/games.nix
    uninstallUnmanaged = false; # não remove flatpaks instalados à mão
  };
}
