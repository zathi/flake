# Programação: neovim (LazyVim), rust, direnv e os agentes de IA (Claude Code e Codex)
{ pkgs, ... }:
{
  # A config do LazyVim fica em ~/.config/nvim, fora do flake (starter clonado à mão),
  # para o lazy.nvim poder instalar plugins e gravar o lazy-lock.json.
  home.packages = with pkgs; [
    neovim
    # o que o LazyVim usa por fora
    gcc # compila os parsers do treesitter; também é o linker (cc) do rustc
    gnumake
    tree-sitter
    ripgrep # busca de texto
    fd # busca de arquivos
    fzf
    lazygit # <leader>gg
    nodejs # vários servidores de linguagem do mason
    unzip # o mason extrai downloads
    curl
    wget

    rustup # cargo, rustc, rustfmt, clippy e rust-analyzer; depois do primeiro rebuild: `rustup default stable`
  ];

  home.sessionPath = [ "$HOME/.cargo/bin" ]; # binários do `cargo install`

  # entra na devShell do projeto sozinho ao abrir a pasta (.envrc com `use flake`); 1ª vez em cada projeto: `direnv allow`
  programs.direnv = {
    enable = true; # a integração com o fish vem junto
    nix-direnv.enable = true; # guarda a devShell em cache e evita que o GC apague
  };

  programs.claude-code.enable = true;
  programs.codex.enable = true;
  programs.opencode.enable = false;

  xdg.mimeApps.defaultApplications."x-scheme-handler/claude-cli" = [
    "claude-code-url-handler.desktop"
  ]; # login do claude code volta do navegador (o .desktop é criado por ele em ~/.local/share/applications)
}
