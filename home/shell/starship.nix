let
  # pílula: cinza neutro do livery com texto claro e pontas arredondadas (Nerd Font)
  pill = text: "[](bright-black)[ ${text} ](bg:bright-black fg:bright-white)[](bright-black)";
in
{
  programs.starship = {
    enable = true; # estilos usam nomes ANSI ("bright-black"...): seguem as cores do terminal
    settings = {
      add_newline = true; # linha em branco antes do prompt

      # linha 1: pílulas (tempo, pasta, git, nix); linha 2: ● ▸
      format = "($username$hostname )($cmd_duration )$directory( $git_branch)( $nix_shell)$line_break$character";

      username = {
        # só aparece em SSH ou como root
        format = pill "$user";
      };
      hostname = {
        ssh_only = true;
        format = pill "@$hostname";
      };

      cmd_duration = {
        min_time = 5000; # só aparece se o comando levou mais de 5 s
        format = pill "◑ $duration";
      };

      directory = {
        format = pill " → $path$read_only";
        home_symbol = "⌂";
        read_only = " ";
        truncation_length = 3; # mostra no máximo 3 pastas
        truncate_to_repo = false; # não corta na raiz do repositório git
      };

      git_branch = {
        format = pill " $branch";
      };

      nix_shell = {
        # dentro de nix develop / nix-shell
        format = pill "❄ $state";
        impure_msg = "nix";
        pure_msg = "nix pure";
      };

      character = {
        success_symbol = "[● ▸](bright-black)";
        error_symbol = "[✘ ▸](bold red)"; # o último comando falhou
      };
    };
  };
}
