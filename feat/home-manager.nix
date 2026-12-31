{
  inputs,
  config,
  hostName,
  username,
  ...
}:
let
  filename = "${username}@${hostName}.nix";
in
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  home-manager = {
    backupFileExtension = "xbackup";
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${username} = ../home/${filename};
  };
}
