# Entra na devShell do projeto sozinho ao abrir a pasta (arquivo .envrc com `use flake`).
# Na primeira vez em cada projeto: `direnv allow`.
{
  programs.direnv = {
    enable = true; # a integração com o fish vem junto
    nix-direnv.enable = true; # guarda a devShell em cache e evita que o GC apague
  };
}
