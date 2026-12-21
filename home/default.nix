{ pkgs, inputs, ... }:
{
  home.username = "rob";
  home.homeDirectory = "/home/rob";
  home.stateVersion = "25.11";

  # Phase 1: keep this minimal and avoid duplicating settings already
  # managed system-wide (such as the current Vim setup).
  programs.git.enable = true;
}
