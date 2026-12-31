# base
{
  pkgs,
  ...
}:
{
  environment.systemPackages = [
    pkgs.file
    pkgs.pstree
  ];
  programs.bash.enable = true;
  programs.vim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.vim-full;
  };
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;
  time.timeZone = "America/Chicago";
  system.stateVersion = "25.11";
}
