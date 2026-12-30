{
  description = "Minimal NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    duplex.url = "github:pastor-robert/duplex";
    duplex.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      duplex,
      ...
    }@inputs:
    let
      pkgs = self.nixosConfigurations.lonsdaleite.pkgs;
    in
    {
      # OS for Rob's personal laptop
      nixosConfigurations.lonsdaleite = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          inherit duplex;
          hostName = "lonsdaleite";
        };
        modules = [
          ./lonsdaleite

          # Optional - use these if you want a graphical workstation
          feat/desktop.nix
          feat/console.nix

          feat/comma.nix
          # inputs.nix-index-database.nixosModules.nix-index
          # { programs.nix-index-database.comma.enable = true; }

          feat/printing.nix

          feat/home-manager.nix

          feat/virt.nix

          ./lonsdaleite/magic.nix
          feat/uniutils
          feat/base.nix
          feat/net.nix
          users/${"rob@lonsdaleite.nix"}
        ];
      };

      nixosConfigurations.t14s = nixpkgs.lib.nixosSystem {
        system = "aarch64";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          feat/printing.nix
        ];
      };

      # $HOME for Rob's personal laptop
      homeConfigurations."rob@lonsdaleite" = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./home/default.nix ];
      };

      devShells."x86_64-linux" = import ./shells.nix { inherit pkgs; };
      devShells."aarch64" = import ./shells.nix { inherit pkgs; };
    };
}
