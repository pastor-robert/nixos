{
  config,
  pkgs,
  lib,
  ...
}:
let
  homeDirectory = config.home.homeDirectory;
  gdriveMountDir = "${homeDirectory}/gdrive/MyDrive";
  gdriveSharedMountDir = "${homeDirectory}/gdrive/SharedDrives";
in
{
  # Create mount point directories
  home.activation.createRcloneMountPoints = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "${gdriveMountDir}"
    run mkdir -p "${gdriveSharedMountDir}"
  '';

  # Systemd user services for rclone mounts
  systemd.user.services = {
    rclone-gdrive = {
      Unit = {
        Description = "Mount Google Drive with rclone";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "simple";
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${gdriveMountDir}";
        ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: ${gdriveMountDir} --vfs-cache-mode full --vfs-cache-max-age 72h --vfs-read-chunk-size 128M --vfs-read-chunk-size-limit off --buffer-size 128M --poll-interval 15s --dir-cache-time 72h --log-level INFO";
        ExecStop = "/run/wrappers/bin/fusermount -u ${gdriveMountDir}";
        Restart = "on-failure";
        RestartSec = "10s";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };

    rclone-gdrive-shared = {
      Unit = {
        Description = "Mount 'Shared with me' Google Drive files with rclone";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "simple";
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${gdriveSharedMountDir}";
        ExecStart = "${pkgs.rclone}/bin/rclone mount gdrive: ${gdriveSharedMountDir} --drive-shared-with-me --vfs-cache-mode full --vfs-cache-max-age 72h --vfs-read-chunk-size 128M --vfs-read-chunk-size-limit off --buffer-size 128M --poll-interval 15s --dir-cache-time 72h --log-level INFO";
        ExecStop = "/run/wrappers/bin/fusermount -u ${gdriveSharedMountDir}";
        Restart = "on-failure";
        RestartSec = "10s";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
