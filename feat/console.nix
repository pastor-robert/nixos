{ pkgs, ... }:
{
  specialisation.console.configuration = {
    systemd.defaultUnit = pkgs.lib.mkForce "multi-user.target";
    systemd.services."getty@tty1".enable = true;
  };

  time.timeZone = "America/Chicago";
}
