{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "mathiasaug";
        email = "264722336+zathi@users.noreply.github.com"; # noreply do GitHub: não expõe o e-mail real
      };

      init.defaultBranch = "main";

      url."git@github.com:".insteadOf = [
        # usa SSH para qualquer URL do GitHub
        "https://github.com/"
        "http://github.com/"
        "git://github.com/"
      ];
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh"; # clona/pusha pela mesma chave SSH do git
  };
}
