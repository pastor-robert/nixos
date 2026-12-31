{
  lib,
  ...
}:
let
  username = "rob";
  homeDirectory = "/home/${username}";
  name = "Rob Adams";
  email = "rob@rob-adams.us";
in
{
  options.my = {
    username = lib.mkOption { type = lib.types.str; };
    homeDirectory = lib.mkOption { type = lib.types.str; };
    name = lib.mkOption { type = lib.types.str; };
    email = lib.mkOption { type = lib.types.str; };
  };

  imports = [
    ./gdrive.nix
    ./ai.nix
    ./stateVersion.nix
    ./git.nix
    ./bash.nix
    ./rg.nix
  ];

  config.my = {
    inherit username;
    inherit homeDirectory;
    inherit name;
    inherit email;
  };

  config.home = {
    inherit username;
    inherit homeDirectory;
  };
}
