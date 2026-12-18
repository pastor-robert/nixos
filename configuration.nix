{ config, pkgs, ... }:
{
  # Include the results of the hardware scan.
  imports = [ ./hardware-configuration.nix ];

  # --- Copy your working boot, networking, and user blocks from /etc/nixos.bak ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  networking.hostName = "lonsdaleite";
  networking.networkmanager.enable = true;

  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services = {
    openssh.enable = true;
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
  };
  time.timeZone = "America/Chicago";

  users.users.rob = {
    description = "Rob Adams";
    extraGroups = [ "wheel" "networkmanager" ];
    isNormalUser = true;
  };

  # -------------------------------------------------------------------------------

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Don't need this yet
  # nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    vim
    git
  ];

  programs.bash.enable = true;

  # Keep the exact version from your original /etc/nixos.bak/configuration.nix
  system.stateVersion = "25.11";
}

