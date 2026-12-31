_: {
  programs.bash.enable = true;
  programs.bash.initExtra = builtins.readFile ./bash-init.sh;
}
