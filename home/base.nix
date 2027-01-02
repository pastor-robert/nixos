# base
{
  pkgs,
  nix-index-database,
  ...
}:
{
  imports = [
    nix-index-database.homeModules.default
  ];

  home.packages = [
    pkgs.file
    pkgs.pstree
    pkgs.xclip
    pkgs.coreutils-full
  ];
  programs = {
    nix-index-database.comma.enable = true;
    vim = {
      enable = true;
      defaultEditor = true;
      # package = pkgs.vim-full;
      packageConfigurable = pkgs.vim-full;
    };
    kitty = {
      enable = true;
      shellIntegration.enableBashIntegration = true;
    };
  };
  nixpkgs.config.allowUnfree = true;
  targets.genericLinux.enable = true;
}
