# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running 'nixos-help').

{ config, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  systemd.services.fwupd-refresh = {
    after = [ "polkit.service" ];
    wants = [ "polkit.service" ];
  };

  # Bootloader.
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 20;
      };
      efi.canTouchEfiVariables = true;
    };
    binfmt.emulatedSystems = [ "armv7l-linux" ];
    extraModulePackages = [
      # config.boot.kernelPackages.rtl8821au
    ];
  };

  networking = {
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
    hostName = "lonsdaleite";

    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networkmanager.enable = true;
    networkmanager.plugins = [ pkgs.networkmanager-openconnect ];
    extraHosts = ''
      # Tailscale network.
      # 100.70.52.120 iti-evo
      # 100.64.15.69 iti-m3
      # 100.87.82.107 iti-prec
      # 100.108.142.75 m2
      # 100.116.43.88 x1-old
      # 100.70.83.59 x1
      # 100.123.250.50 hp
      # 100.80.171.24 iti-lx2
    '';
    firewall.trustedInterfaces = [
      "virbr0"
      "incusbr0"
    ];
    nftables.enable = true;
  };
  services = {
    openssh.enable = true;
    tailscale.enable = true;
  };

  # Incus
  virtualisation = {
    incus = {
      enable = true;
      ui.enable = true;
      package = pkgs.incus;
      preseed = {
        config = {
          "core.https_address" = ":8443";
        };
        networks = [
          {
            config = {
              "ipv4.address" = "auto";
              "ipv6.address" = "auto";
            };
            "name" = "incusbr0";
            "type" = "";
          }
        ];
        storage_pools = [
          {
            config = {
              "source" = "/home/incus/storage-pools/home";
            };
            "description" = "";
            "name" = "home";
            "driver" = "dir";
          }
          {
            config = {
              "source" = "/data/incus/storage-pools/home";
            };
            "description" = "";
            "name" = "data";
            "driver" = "dir";
          }
        ];
        storage_volumes = [ ];
        profiles = [
          {
            description = "";
            devices = {
              eth0 = {
                "name" = "eth0";
                "network" = "incusbr0";
                "type" = "nic";
              };
              root = {
                path = "/";
                pool = "home";
                type = "disk";
              };
            };
            name = "default";
            project = "default";
          }
        ];
        projects = [ ];
        certificates = [ ];
        #  cluster = null;
      };
    };

    # podman
    containers.enable = true;
    podman = {
      enable = false;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";

    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services = {
    xserver.enable = true;

    # Enable the KDE Plasma Desktop Environment.
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;
    xserver.windowManager.windowmaker.enable = true;
  };
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
  };

  services.greetd = {
    enable = false;
    settings = {
      default_session = {
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --time --remember --cmd startplasma-wayland --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --xsessions ${config.services.displayManager.sessionData.desktops}/share/xsessions";
        user = "greeter";
      };
    };
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  #services.avahi = {
  #  enable = true;
  #  nssmdns = false; # Disable default
  #};
  #system.nssModules = with pkgs.lib; optional (!config.services.avahi.nssmdns) pkgs.nssmdns;
  #system.nssDatabases.hosts = with pkgs.lib; optionals (!config.services.avahi.nssmdns) (mkMerge [
  #  (mkOrder 900 [ "mdns4_minimal [NOTFOUND=return]" ])
  #  (mkOrder 1501 [ "mdns4" ])
  #]);

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  security.pam.services.sdcv.enableKwallet = true;
  # security.kwallet.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.rob = {
    initialPassword = "password";
    isNormalUser = true;
    description = "Rob Adams";
    extraGroups = [
      "networkmanager"
      "wheel"
      "incus-admin"
      "incus"
      "podman"
      "libvirtd"
      "kvm"
      "dialout"
      "docker"
    ];
    packages = with pkgs; [
      #  thunderbird
    ];
  };

  programs = {
    vim = {
      enable = true;
      defaultEditor = true;
      package = pkgs.vim-full;
    };
    appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs = pkgs: [
          pkgs.python3
          # If the AppImage also needs specific Python libraries, include them like this:
          # (pkgs.python3.withPackages (ps: [ ps.requests ps.numpy ]))
        ];
      };
    };

    # Install firefox.
    firefox.enable = true;

    # Enable FUSE for user mounts (rclone)
    fuse.userAllowOther = true;

    # pipx runs its own copy of swig. Of course it is dynamic
    nix-ld.enable = true;

    git = {
      enable = true;
      config.init.defaultBranch = "main";
    };

    xonsh.enable = true;
    bash.enableLsColors = false;
    # bash.shellAliases.ls = null;

    nm-applet.enable = true;

  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment = {
    systemPackages = with pkgs; [
      #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      #  wget
      google-chrome
      gparted
      openconnect
      networkmanager-openconnect
      # ghostty
      windowmaker
      dive
      podman-tui
      podman-compose

      # Various slack clients
      slack
      # slacky
      slackdump
      # slack-term
      # pdfly
      powertop
      # pre-commit
      swtpm
      # "edk2-ovmf"
      gnome-boxes
      dnsmasq
      phodav

      webkitgtk_4_1
      networkmanagerapplet
      kdePackages.kwalletmanager
      kdePackages.kwallet

      winboat

      qrencode

    ];
    pathsToLink = [
      "/share/xdg-desktop-portal"
      "/share/applications"
    ];
    shellAliases = {
      l = null;
      ll = null;
      ls = null;
      lsl = null;
    };
  };

  powerManagement.powertop.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

  # Enable the libvirtd daemon
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      swtpm.enable = true;
      # ovmf.packages = [ pkgs.OVMFFull.fd ];
    };
  };
  virtualisation.spiceUSBRedirection.enable = true;

  virtualisation.docker.enable = true;

  # Install virt-manager
  programs.virt-manager.enable = true;

  # Add your user to the libvirtd group to manage VMs without sudo
}
