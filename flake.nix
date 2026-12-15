{
  description = "Multi-machine Nix flake for NixOS and Home Manager";

  inputs = {
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      #url = "github:nix-community/home-manager/release-25.11";
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # for command_not_found_handler
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    git-hooks.url = "github:cachix/git-hooks.nix";
    git-hooks.inputs.nixpkgs.follows = "nixpkgs";
    duplex.url = "github:pastor-robert/duplex";
    duplex.inputs.nixpkgs.follows = "nixpkgs";
    instagui.url = "github:pastor-robert/instagui";
    instagui.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      nix-index-database,
      home-manager,
      git-hooks,
      duplex,
      instagui,
      nixpkgs-unstable,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      pre-commit-check = git-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          nixfmt.enable = true;
          statix.enable = true;
          deadnix.enable = true;
        };
      };
      mkNixosSystem =
        hostname:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/${hostname}

            # for command_not_found_handler, and nix-locate
            nix-index-database.nixosModules.default

            # wrap and install comma
            { programs.nix-index-database.comma.enable = true; }
          ];
        };
    in
    {
      # checks.${system} = { inherit pre-commit-check; };
      #checks.${system}.pre-commit-check = git-hooks.lib.${system}.run {
      #  src = ./.;
      #  hooks = {
      #    nixpkgs-fmt.enable = true; # Formats .nix files
      #    statix.enable = true;      # Lints Nix code for antipatterns
      #    deadnix.enable = true;     # Finds unused Nix code
      #  };
      #};
      checks.${system}.pre-commit-check = pre-commit-check;

      nixosConfigurations.aws = mkNixosSystem "aws";
      nixosConfigurations.lonsdaleite = mkNixosSystem "lonsdaleite";

      homeConfigurations = {
        "rob@lonsdaleite" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit duplex;
            inherit instagui;
            inherit pkgs-unstable;
          };
          modules = [
            ./home/shared.nix
            ./home/lonsdaleite.nix
            ./home/duplex.nix
            ./home/instagui.nix
            ./home/md2pdf.nix
          ];
        };
        "rob@aws" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit duplex; };
          modules = [
            ./home/shared.nix
            ./home/aws.nix
            ./home/duplex.nix
          ];
        };

        "robadams@u20-noah-1" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = { inherit duplex; };
          modules = [
            ./home/shared.nix
            ./home/u20-noah-1.nix
            ./home/duplex.nix
          ];
        };
      };

      devShells.${system} = import ./shells.nix {
        inherit pkgs pre-commit-check;
      };
    };
}
