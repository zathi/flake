{ inputs, pkgs, ... }:
{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  #home.packages = [ pkgs.discord ];

  xdg.mimeApps.defaultApplications."x-scheme-handler/discord" = [ "vesktop.desktop" ]; # links discord:// abrem no vesktop

  programs.nixcord = {
    enable = true;
    discord.enable = false; # só o vesktop

    vesktop = {
      enable = true;
      useSystemVencord = true;
    };

    quickCss = ''
      @import url("https://ridge.codeberg.page/Discord-Adblock/discord-adblock.css");
    ''; # bloqueia anúncios (depende de um site externo)

    config = {
      useQuickCss = true;
      autoUpdate = false; # quem atualiza é o Nix
      autoUpdateNotification = false;

      plugins = {
        # imagens e mídia
        fixImagesQuality.enable = true;
        webScreenShareFixes.enable = true;
        biggerStreamPreview.enable = true;
        hideMedia.enable = true;

        # voz
        disableCallIdle.enable = true; # não sai da call por inatividade
        callTimer.enable = true;
        streamerModeOnStream.enable = true;
        volumeBooster = {
          enable = true;
          multiplier = 2.0;
        };

        # mensagens
        shikiCodeblocks.enable = true; # destaque de código
        fullSearchContext.enable = true;
        voiceMessages.enable = true;
        gifPaste.enable = true;
        betterUploadButton.enable = true;

        # privacidade e interface
        noTrack.enable = true;
        platformIndicators.enable = true;
        showHiddenChannels.enable = true;
        showConnections.enable = true;
        consoleJanitor.enable = true;
        translate.enable = true;

        fakeNitro = {
          enable = true;
          enableEmojiBypass = true;
          emojiSize = 48;
          transformEmojis = true;
          enableStickerBypass = true;
          stickerSize = 160;
          transformStickers = true;
          transformCompoundSentence = false;
          enableStreamQualityBypass = true;
          useHyperLinks = true;
          hyperLinkText = "{{NAME}}";
          disableEmbedPermissionCheck = false;
        };

        ignoreActivities = {
          # não mostra o que você está jogando/ouvindo
          enable = true;
          ignorePlaying = true;
          ignoreStreaming = true;
          ignoreWatching = true;
          ignoreListening = true;
          ignoreCompeting = true;
        };
      };
    };
  };
}
