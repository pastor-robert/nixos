# desktop.nix -- everything you need to go from console login to graphical workstation
{ config, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    google-chrome
    kitty
  ];

  hardware.graphics.enable = true;

  #programs.kitty = {  # should go to hm config soon.
  #    enable = true;
  #    shellIntegration.enableBashIntegration = true;
  #};

  services = {
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    greetd = {
      enable = false;
      settings = {
        default_session = {
          command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd startplasma-wayland --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --xsessions ${config.services.displayManager.sessionData.desktops}/share/xsessions";
          user = "greeter";
        };
      };
    };
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    xserver = {
      enable = true;
      windowManager.windowmaker.enable = true;
      xkb = {
        layout = "us";
        variant = "";
      };
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
  };

}
