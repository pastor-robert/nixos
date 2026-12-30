{ pkgs, ... }:
{
  # Most user-facing tools are managed by Home Manager (home/default.nix).
  environment.systemPackages = [
    (pkgs.callPackage ./uniutils.nix { })
  ];
}
