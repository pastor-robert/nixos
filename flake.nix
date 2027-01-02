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
      nix-index-database,
      ...
    }@inputs:
    let
      pkgs_x86 = self.nixosConfigurations.lonsdaleite.pkgs;
      pkgs_arm = self.nixosConfigurations.t14s.pkgs;
    in
    {
      # OS for Rob's personal laptop
      nixosConfigurations.lonsdaleite = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          inherit duplex;
          hostName = "lonsdaleite";
          username = "rob";
        };
        modules = [
          ./lonsdaleite

          feat/base.nix
          lonsdaleite/binfmt.nix
          feat/comma.nix
          feat/console.nix
          feat/desktop.nix
          feat/home-manager.nix
          feat/net.nix
          feat/printing.nix
          feat/uniutils
          feat/virt.nix

          users/${"rob@lonsdaleite.nix"}
        ];
      };

      # OS for Rob's ITI work laptop
      nixosConfigurations.t14s = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = {
          inherit inputs;
          inherit duplex;
          hostName = "t14s";
          username = "robadams";
        };
        modules = [
          ./t14s

          feat/base.nix
          feat/comma.nix
          feat/console.nix
          feat/desktop.nix
          feat/home-manager.nix
          feat/net.nix
          feat/printing.nix
          feat/uniutils
          feat/virt.nix

          users/${"robadams@t14s.nix"}
        ];
      };

      # $HOME for Rob's personal laptop
      homeConfigurations."rob@lonsdaleite" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = pkgs_x86;
        modules = [ ./home/${"rob@lonsdaleite.nix"} ];
      };

      # $HOME for Rob's work laptop
      homeConfigurations."robadams@t14s" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = pkgs_arm;
        extraSpecialArgs = {
          inherit nix-index-database;
        };
        modules = [ ./home/${"robadams@t14s.nix"} ];
      };

      devShells."x86_64-linux" = import ./shells.nix { pkgs = pkgs_x86; };
      devShells."aarch64-linux" = import ./shells.nix { pkgs = pkgs_arm; };
    };
}
