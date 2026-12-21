{ inputs, ... }:
{
  imports = [
    # arquivos/pastas com "_" no início são ignorados
    (inputs.import-tree ./core)
    (inputs.import-tree ./nix)
    (inputs.import-tree ./network)
    (inputs.import-tree ./programs)
    (inputs.import-tree ./desktop)
    (inputs.import-tree ./hardware)
    (inputs.import-tree ./games)
  ];
}
