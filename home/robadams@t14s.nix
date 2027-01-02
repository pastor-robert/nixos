{
  lib,
  ...
}:
let
  username = "robadams";
  homeDirectory = "/home/${username}";
  name = "Rob Adams";
  email = "robadams@illinois.edu";
in
{
  options.my = {
    username = lib.mkOption { type = lib.types.str; };
    homeDirectory = lib.mkOption { type = lib.types.str; };
    name = lib.mkOption { type = lib.types.str; };
    email = lib.mkOption { type = lib.types.str; };
  };

  imports = [
    ./base.nix
    ./gdrive.nix
    ./ai.nix
    ./stateVersion.nix
    ./git.nix
    ./bash.nix
    ./rg.nix
    ./chrome.nix
  ];

  config = {
    my = {
      inherit username;
      inherit homeDirectory;
      inherit name;
      inherit email;
    };

    home = {
      inherit username;
      inherit homeDirectory;
    };
    programs.home-manager.enable = true;
  };
}
