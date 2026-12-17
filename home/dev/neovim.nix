# Neovim com LazyVim. A config fica em ~/.config/nvim, fora do flake (starter do LazyVim clonado à mão),
# para o lazy.nvim poder instalar plugins e gravar o lazy-lock.json.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    neovim
    # o que o LazyVim usa por fora
    gcc # compila os parsers do treesitter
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
  ];
}
