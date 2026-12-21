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

    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    tuimessenger.url = "github:whyyor/tuimessenger"; # WhatsApp, Telegram, Slack, Signal... in the terminal

    pulsar = {
      # ref=main: only committed work, the clone has uncommitted changes
      url = "git+file:///home/mad/Projects/discontinued/shell-antiga?ref=main"; # my shell (quickshell); local clone only, its GitHub repo is gone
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

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt); # nix fmt
    };
}
