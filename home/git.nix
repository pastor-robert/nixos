{
  config,
  ...
}:
{
  programs = {
    git = {
      enable = true; # Generates ~/.config/git/config
      lfs.enable = true;

      settings = {
        user = {
          inherit (config.my) name email;
        };
        init.defaultBranch = "main";
        push.autoSetupRemote = true;
        alias = {
          # co = "checkout";
          # ci = "commit";
          # s = "status";
        };
      };
    };
  };
}
