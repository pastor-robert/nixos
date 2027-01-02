_: {
  programs = {
    bash = {
      enable = true;
      initExtra = builtins.readFile ./bash-init.sh;
    };
    direnv = {
      enable = true;
      enableBashIntegration = true;
    };
  };
}
