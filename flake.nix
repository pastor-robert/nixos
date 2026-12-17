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

      # One definition of each machine's home configuration, used both by
      # the NixOS module below and by the standalone homeConfigurations.
      homeModules = {
        lonsdaleite = [
          ./home/shared.nix
          ./home/lonsdaleite.nix
          ./home/duplex.nix
          ./home/instagui.nix
          ./home/md2pdf.nix
        ];
        # Vestigial: aws is turned off, kept for reference/revival.
        aws = [
          ./home/shared.nix
          ./home/aws.nix
          ./home/duplex.nix
        ];
        u20-noah-1 = [
          ./home/shared.nix
          ./home/u20-noah-1.nix
          ./home/duplex.nix
        ];
      };

      homeExtraSpecialArgs = {
        lonsdaleite = {
          inherit duplex;
          inherit instagui;
          inherit pkgs-unstable;
        };
        aws = { inherit duplex; };
        u20-noah-1 = { inherit duplex; };
      };

      mkHome =
        hostname:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = homeExtraSpecialArgs.${hostname};
          modules = homeModules.${hostname};
        };

      # A NixOS system, optionally with a home configuration folded in.
      # Pass homeUser to integrate Home Manager as a NixOS module (one
      # nixos-rebuild switch activates both); omit it for a NixOS-only
      # machine. Home-Manager-only machines use mkHome above. All three
      # kinds live in this one repo.
      mkNixosSystem =
        {
          hostname,
          homeUser ? null,
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/${hostname}

            # for command_not_found_handler, and nix-locate
            nix-index-database.nixosModules.default

            # wrap and install comma
            { programs.nix-index-database.comma.enable = true; }
          ]
          ++ nixpkgs.lib.optionals (homeUser != null) [
            home-manager.nixosModules.home-manager
            {
              # useGlobalPkgs below means home packages come from the
              # system pkgs, so it needs the same allowUnfree as the
              # standalone pkgs defined above.
              nixpkgs.config.allowUnfree = true;

              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                # Move pre-existing files out of the way instead of
                # failing activation on the first integrated switch.
                backupFileExtension = "hm-backup";
                extraSpecialArgs = homeExtraSpecialArgs.${hostname};
                users.${homeUser} = {
                  imports = homeModules.${hostname};
                };
              };
            }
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

      nixosConfigurations.lonsdaleite = mkNixosSystem {
        hostname = "lonsdaleite";
        homeUser = "rob";
      };
      # aws was turned off; its host and home files are kept in the repo
      # but no longer built. Uncomment to revive it.
      # nixosConfigurations.aws = mkNixosSystem {
      #   hostname = "aws";
      #   homeUser = "rob";
      # };

      homeConfigurations = {
        # rob@lonsdaleite is now also built into the NixOS configuration
        # above. This standalone output is kept as a fallback during the
        # transition; once the integrated switch is proven, delete it so
        # there is exactly one way to activate that home configuration.
        # Do not run home-manager switch for it after integrating.
        "rob@lonsdaleite" = mkHome "lonsdaleite";
        # "rob@aws" = mkHome "aws";

        # Not a NixOS machine, so this one stays standalone.
        "robadams@u20-noah-1" = mkHome "u20-noah-1";
      };

      devShells.${system} = import ./shells.nix {
        inherit pkgs pre-commit-check;
      };
    };
}
