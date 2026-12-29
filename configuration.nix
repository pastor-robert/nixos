{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    # Required
    ./hardware-configuration.nix

    # Optional - use this if you want a graphical workstation
    ./desktop.nix

    # Optional, but useful
    inputs.nix-index-database.nixosModules.nix-index
    { programs.nix-index-database.comma.enable = true; }

    # Optional, but includes cups, md2pdf and duplex
    ./printing.nix

    # Optional: integrate Home Manager for user environment
    ./home-manager.nix

    # Optional: VM
    ./virt.nix

    # Workarounds
    ./magic.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    "i915.enable_psr=0"
    "i915.enable_dc=0"
  ];

  # OK, you technically don't need any of these programs in a
  # minimal system. But I can't live without vi!
  programs.bash.enable = true;
  programs.vim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.vim-full;
  };
  # Most user-facing tools are managed by Home Manager (home/default.nix).
  environment.systemPackages = [
    pkgs.file
    ( pkgs.callPackage ./uniutils/uniutils.nix { } )
  ];

  networking.hostName = "lonsdaleite";
  networking.networkmanager.enable = true;
  services.openssh.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  specialisation.console.configuration = {
    systemd.defaultUnit = pkgs.lib.mkForce "multi-user.target";
    systemd.services."getty@tty1".enable = true;
  };

  time.timeZone = "America/Chicago";

  users.users.rob = {
    description = "Rob Adams";
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    isNormalUser = true;
  };

  # Keep the exact version from your original /etc/nixos.bak/configuration.nix
  system.stateVersion = "25.11";
}
