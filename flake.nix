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
      system = "x86_64-linux";
      pkgs = self.nixosConfigurations.lonsdaleite.pkgs;
    in
    {
      nixosConfigurations.lonsdaleite = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
        ];
      };

      devShells.${system} = import ./shells.nix { inherit pkgs; };
    };
}
