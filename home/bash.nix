{ config, ...} : {
  programs.bash.enable = true;
  programs.bash.initExtra = "unalias -a";
}
