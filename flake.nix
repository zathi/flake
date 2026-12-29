{
  description = "mad's flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    import-tree.url = "github:denful/import-tree"; # imports every .nix file in a folder

    sysc-greet = {
      url = "github:Nomadcxx/sysc-greet"; # login screen
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=v0.8.0"; # declarative flatpaks

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ardia = {
      url = "github:ardia-browser/ardia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    openwhispr = {
      url = "https://github.com/OpenWhispr/openwhispr/archive/refs/heads/main.tar.gz"; # voice dictation; main, because each release tag still packages the previous version
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tuimessenger.url = "github:whyyor/tuimessenger"; # WhatsApp, Telegram, Slack, Signal... in the terminal

    pole = {
      # my desktop shell for niri (quickshell); a tarball because the repo uses SHA-256 git objects, which Nix can't read through git or github:
      url = "https://github.com/zathi/pole/archive/refs/heads/restart-0.15.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # tarball, not git: the repo uses sha256 object ids, which the nix git fetcher cannot read (and it skips the rate-limited API)
    livery-theme.url = "https://github.com/zathi/livery-theme/archive/refs/heads/main.tar.gz"; # Livery theme for every app (home/desktop/theme.nix)
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" ];
    in
    {
      nixosConfigurations = import ./hosts { inherit self inputs; };

      overlays.default = import ./pkgs; # my own packages (pkgs/), added to every host's pkgs in system/nix.nix

      # `nix build .#exe-sandbox` builds one of them on its own (e.g. to test an update)
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };
        in
        {
          inherit (pkgs) exe-sandbox;
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt); # nix fmt
    };
}
