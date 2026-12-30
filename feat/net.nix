{ hostName, ... }:
{
  networking.hostName = hostName;
  networking.networkmanager.enable = true;
  services.openssh.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
