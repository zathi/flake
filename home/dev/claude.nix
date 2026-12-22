# Claude Code (cli, do nixpkgs) e o app de desktop (beta de Linux, empacotado do .deb do repositório apt da Anthropic).
# Atualizar o app: versão nova em https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
# (campos Version e SHA256), trocar `version` e `hash` abaixo.
{ pkgs, ... }:
let
  version = "18.57950.2";

  app = pkgs.stdenvNoCC.mkDerivation {
    pname = "claude-desktop-unwrapped";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
      sha256 = "de426079f44620487d159b368d3129ebd6bd88d9756ef9dceb4104896dbbb8f4";
    };
    nativeBuildInputs = [ pkgs.dpkg ];
    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions --no-same-owner"; # sem o setuid do chrome-sandbox
    installPhase = ''
      mkdir -p $out
      cp -r usr/lib usr/share $out/
      rm -rf $out/share/lintian $out/share/doc
    '';
    dontPatchELF = true;
    dontStrip = true;
  };

  # no FHS (bubblewrap) o root vira `nobody`, e o ssh recusa o ~/.ssh/config do store ("Bad owner"); com -F ele não checa o dono
  ssh-fhs = pkgs.symlinkJoin {
    name = "openssh-fhs";
    paths = [ pkgs.openssh ];
    postBuild = ''
      rm $out/bin/ssh
      cat > $out/bin/ssh <<'EOF'
      #!${pkgs.runtimeShell}
      [ -e "$HOME/.ssh/config" ] && exec ${pkgs.openssh}/bin/ssh -F "$HOME/.ssh/config" "$@"
      exec ${pkgs.openssh}/bin/ssh "$@"
      EOF
      chmod +x $out/bin/ssh
    '';
  };

  # roda dentro de um FHS (como no Debian): o app e o Claude Code que ele baixa esperam /usr/lib
  claude-desktop = pkgs.buildFHSEnv {
    pname = "claude-desktop";
    inherit version;
    targetPkgs =
      pkgs: with pkgs; [
        app
        alsa-lib
        at-spi2-atk
        at-spi2-core
        bubblewrap
        cacert
        cairo
        cups
        dbus
        expat
        glib
        gtk3
        libappindicator-gtk3 # ícone na bandeja
        libdrm
        libgbm
        libGL
        libnotify
        libsecret # login salvo no gnome-keyring
        libuuid
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        libxshmfence
        libxtst
        nspr
        nss
        ssh-fhs # ssh e git dentro do app (sessões e terminal do Claude)
        pango
        pipewire
        libpulseaudio # microfone: o electron grava pelo pulse (pipewire-pulse); sem ela cai no alsa e não acha nada
        socat
        systemd # libudev
        vulkan-loader
        xdg-utils
      ];
    runScript = "/usr/lib/claude-desktop/claude-desktop --password-store=gnome-libsecret --disable-accelerated-2d-canvas"; # canvas 2D pela GPU sai preto com NVIDIA no Wayland (a onda do ditado por voz); no niri o Electron não detecta o keyring e cai no basic_text (pede aprovação a cada abertura)
    extraInstallCommands = ''
      mkdir -p $out/share
      cp -r ${app}/share/applications ${app}/share/icons ${app}/share/pixmaps $out/share/
    '';
  };
in
{
  programs.claude-code.enable = true;

  home.packages = [ claude-desktop ];

  xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/claude" = [ "com.anthropic.Claude.desktop" ]; # login volta do navegador para o app
    "x-scheme-handler/claude-cli" = [ "claude-code-url-handler.desktop" ]; # o mesmo para o claude code
  };
}
