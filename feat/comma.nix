# comma.nix - I can't live without comma
{
  inputs,
  ...
}:
{
  imports = [
    inputs.nix-index-database.nixosModules.nix-index
    { programs.nix-index-database.comma.enable = true; }
  ];
}
