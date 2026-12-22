{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "zathi";
        email = "zathi@pm.me";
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
