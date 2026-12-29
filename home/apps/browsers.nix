# Navegadores: Ardia (o padrão), Zen (com extensões e mods), LibreWolf e Helium
{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  extension = id: {
    # instala/mantém a extensão pela loja da Mozilla
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";
    installation_mode = "force_installed";
  };
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  home.packages = [
    inputs.helium.packages.${system}.default
    inputs.ardia.packages.${system}.default
  ];

  home.sessionVariables.BROWSER = "ardia";

  xdg.mimeApps.defaultApplications =
    lib.genAttrs [
      "text/html"
      "application/xhtml+xml"
      "application/x-extension-htm"
      "application/x-extension-html"
      "application/x-extension-shtml"
      "application/x-extension-xht"
      "application/x-extension-xhtml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
    ] (_: [ "ardia.desktop" ])
    // lib.genAttrs [
      "application/json"
      "text/plain"
      "x-scheme-handler/mailto"
    ] (_: [ "zen-beta.desktop" ]); # o Ardia não declara estes tipos

  programs.librewolf.enable = true;

  programs.zen-browser = {
    enable = true;

    policies.ExtensionSettings = {
      "uBlock0@raymondhill.net" = extension "uBlock0@raymondhill.net"; # uBlock Origin
      "addon@darkreader.org" = extension "addon@darkreader.org"; # Dark Reader
      "vpn@proton.ch" = extension "vpn@proton.ch"; # Proton VPN
      "myallychou@gmail.com" = extension "myallychou@gmail.com"; # Unhook (YouTube sem recomendações/shorts)
    };

    profiles.default = {
      mods = [
        "c01d3e22-1cee-45c1-a25e-53c0f180eea8" # Ghost Tabs
        "642854b5-88b4-4c40-b256-e035532109df" # Transparent Zen
      ];

      search = {
        force = true;
        default = "ddg";
        privateDefault = "ddg";
      };

      settings = {
        "zen.view.window.scheme" = 0; # tema escuro
        "zen.view.compact.enable-at-startup" = true; # abre no modo compacto
        "zen.tabs.ctrl-tab.ignore-essential-tabs" = true;
        "zen.tabs.ctrl-tab.ignore-pending-tabs" = true;
        "zen.spaces-sync.normal-tabs" = true;

        "browser.ctrlTab.sortByRecentlyUsed" = true; # Ctrl+Tab na ordem de uso
        "browser.download.useDownloadDir" = false; # pergunta onde salvar
        "browser.newtabpage.activity-stream.showSearch" = false;
        "general.autoScroll" = true; # rolagem com o botão do meio
        "dom.forms.autocomplete.formautofill" = true;
        "signon.rememberSignons" = false; # não oferece salvar senhas
        "privacy.clearOnShutdown_v2.formdata" = true; # limpa formulários ao fechar

        "network.dns.disablePrefetch" = true; # sem pré-carregar DNS/links
        "network.prefetch-next" = false;
        "network.http.speculative-parallel-limit" = 0;

        # Transparent Zen (mod)
        "mod.sameerasw_zen_animations" = "1";
        "mod.sameerasw_zen_compact_sidebar_type" = "0";
        "mod.sameerasw_zen_empty_tab_logo" = "0";
        "mod.sameerasw_zen_light_tint" = "2";
        "mod.sameerasw.zen_bg_blur" = "3px";
        "mod.sameerasw.zen_bg_color_enabled" = false;
        "mod.sameerasw.zen_bg_img_enabled" = false;
        "mod.sameerasw.zen_bg_img_not_fullscreen" = false;
        "mod.sameerasw.zen_bg_opacity" = "0.8";
        "mod.sameerasw.zen_compact_sidebar_width" = "165px";
        "mod.sameerasw.zen_no_shadow" = false;
        "mod.sameerasw.zen_notab_img_opacity" = "1";
        "mod.sameerasw.zen_notab_img_size" = "150px";
        "mod.sameerasw.zen_tab_switch_anim" = true;
        "mod.sameerasw.zen_trackpad_anim" = false;
        "mod.sameerasw.zen_transparency_color" = "#00000000";
        "mod.sameerasw.zen_transparent_glance_enabled" = true;
        "mod.sameerasw.zen_transparent_sidebar_enabled" = true;
        "mod.sameerasw.zen_urlbar_zoom_anim" = true;
      };
    };
  };
}
