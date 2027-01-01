# Herdr (github.com/herdrdev/herdr-app): app de terminais e agentes de IA, que rodam no herdr-core (nixpkgs).
# Binário pronto; versão e hash novos em https://releases.herdr.dev/app/latest.json
{
  lib,
  stdenv,
  fetchurl,
  herdr-core,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  libGL,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "herdr-app";
  version = "0.1.21";

  src = fetchurl {
    url = "https://releases.herdr.dev/app/${finalAttrs.version}/herdr-app-linux-x86_64.tar.gz";
    sha256 = "bcd5055b2309268cdd9e7fa4b6ddfa3e3abc5c6ffb133dcbe61cea44a4a51d35";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    libxcb
    libxkbcommon
  ];
  runtimeDependencies = [
    # abertas com dlopen
    libGL
    libxkbcommon
    vulkan-loader
    wayland
  ];
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 herdr-app $out/bin/herdr-app
    install -Dm644 herdr-app.svg $out/share/icons/hicolor/scalable/apps/herdr-app.svg
    install -Dm644 LICENSE THIRD-PARTY-NOTICES -t $out/share/licenses/herdr-app
    runHook postInstall
  '';

  # o app não pode se atualizar no /nix/store: quem atualiza é este arquivo
  postFixup = ''
    wrapProgram $out/bin/herdr-app --set HERDR_APP_NO_UPDATE 1 --prefix PATH : ${lib.makeBinPath [ herdr-core ]}
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "herdr-app";
      desktopName = "Herdr";
      comment = "Terminals and coding agents that keep running";
      exec = "herdr-app";
      icon = "herdr-app";
      categories = [ "Development" ];
      startupWMClass = "herdr-app";
    })
  ];

  meta = {
    description = "Desktop app for running terminals and coding agents";
    homepage = "https://herdr.dev";
    mainProgram = "herdr-app";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
